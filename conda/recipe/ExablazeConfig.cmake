# Minimal config defining imported targets used by your codebase

# Compute package prefix from this file location: $prefix/lib/cmake/Exablaze/ExablazeConfig.cmake
get_filename_component(_pkgroot "${CMAKE_CURRENT_LIST_DIR}/../../.." ABSOLUTE)

# Helper (optional): a features shim consumers can link if they want GNU/POSIX extensions
add_library(exablaze::gnu_features INTERFACE IMPORTED GLOBAL)
set_target_properties(exablaze::gnu_features PROPERTIES
  INTERFACE_COMPILE_DEFINITIONS "_GNU_SOURCE;_DEFAULT_SOURCE")

# exablaze::exanic (static)
add_library(exablaze::exanic STATIC IMPORTED GLOBAL)
set_target_properties(exablaze::exanic PROPERTIES
  IMPORTED_LOCATION "${_pkgroot}/lib/libexanic.a"
  # IMPORTANT: only export the parent include dir; vendor headers must be included as <exanic/...>
  INTERFACE_INCLUDE_DIRECTORIES "${_pkgroot}/include"
  # Do NOT set INTERFACE_SYSTEM_INCLUDE_DIRECTORIES here; let the consumer choose.
  INTERFACE_LINK_LIBRARIES "rt;dl"
)

# exablaze::exasock_ext (shared)
add_library(exablaze::exasock_ext SHARED IMPORTED GLOBAL)
set_target_properties(exablaze::exasock_ext PROPERTIES
  IMPORTED_LOCATION "${_pkgroot}/lib/libexasock_ext.so"
  INTERFACE_INCLUDE_DIRECTORIES "${_pkgroot}/include"
  INTERFACE_LINK_LIBRARIES "exablaze::exanic;rt;dl;pthread"
)

# (Optional) If you want to keep headers as SYSTEM for most consumers, you could offer a variant:
# add_library(exablaze::exanic_system INTERFACE IMPORTED)
# set_target_properties(exablaze::exanic_system PROPERTIES
#   INTERFACE_LINK_LIBRARIES exablaze::exanic
#   INTERFACE_SYSTEM_INCLUDE_DIRECTORIES "${_pkgroot}/include")
