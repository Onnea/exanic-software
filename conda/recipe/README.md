# Exablaze Conda recipe (what it is and how to use it)

Overview
- Builds and packages Cisco ExaNIC userspace libraries for Conda:
    - libexanic.a (static)
    - libexasock_ext.so (shared)
    - Headers under include/
- Installs a CMake package config at: $PREFIX/lib/cmake/Exablaze/ExablazeConfig.cmake
    - Exports imported targets:
        - exablaze::exanic (STATIC)
        - exablaze::exasock_ext (SHARED)
        - exablaze::gnu_features (INTERFACE; adds _GNU_SOURCE/_DEFAULT_SOURCE)

What the recipe does
- build.sh runs make install in libs/exanic and libs/exasock with DESTDIR="$PREFIX" and empty PREFIX to stage directly under the Conda prefix.
- Copies ExablazeConfig.cmake into $PREFIX/lib/cmake/Exablaze so CMake `find_package(Exablaze)` works in that environment.
- meta.yaml defines package name (exablaze), version (2.5.0), and minimal runtime (libgcc-ng).

Build and install
- Activate the environment you want to receive the package:
    `conda activate your_env_name`
- (Optional) Increment build:number in meta.yaml when iterating local builds.
- Build the package (replace /path/to with your checkout root):
    
    `RECIPE=/path/to/exanic-software/conda/recipe`
    
    `conda build "$RECIPE"`
- Get the exact artifact filename:
    `PKG_PATH=$(conda build "$RECIPE" --output)`
- (Optional) Index your local channel to install via -c local:

    `conda index "$(conda info --base)/conda-bld"`
- Install into the active env:
  ` install -y "$PKG_PATH"`
    
    OR: `conda install -n your_env_name -y "$PKG_PATH"`
- Verify the CMake package file:
  
  `diff "$CONDA_PREFIX/lib/cmake/Exablaze/ExablazeConfig.cmake" "$RECIPE/ExablazeConfig.cmake"`

Use in a CMake project
- Ensure your Conda env is active, or pass CMAKE_PREFIX_PATH: 
   
   `cmake -S . -B build -DCMAKE_PREFIX_PATH="$CONDA_PREFIX"`
- In CMakeLists.txt:
    ```find_package(Exablaze REQUIRED)
    add_executable(app main.cpp)
    target_link_libraries(app PRIVATE
        exablaze::exanic
        exablaze::exasock_ext
        # optional:
        # exablaze::gnu_features
    )
    ```
- Notes:
    - Headers are exposed via INTERFACE_INCLUDE_DIRECTORIES = $prefix/include; include vendor headers as <exanic/...>.
    - exablaze::exasock_ext depends on exablaze::exanic and links pthread, rt, dl as needed by the config.

Troubleshooting
- If CMake cannot find the package, confirm:
    - You are configuring with the Conda env active, or CMAKE_PREFIX_PATH includes $CONDA_PREFIX.
    - $CONDA_PREFIX/lib/cmake/Exablaze/ExablazeConfig.cmake exists and matches the recipe.
- Rebuild after bumping build:number if you need to overwrite a local package.

Uninstall
- Remove from the environment:
    `conda remove exablaze`
- Reinstall using a new build if needed.
