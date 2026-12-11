CPMAddPackage(
	NAME libvpx
	VERSION 1.12.0
	URL "https://chromium.googlesource.com/webm/libvpx/+archive/03265cd42b3783532de72f2ded5436652e6f5ce3.tar.gz"
	EXCLUDE_FROM_ALL ON
	DOWNLOAD_ONLY YES
)

if(libvpx_ADDED)
	include(ExternalProject)

	# Windows moment
	if(CMAKE_HOST_WIN32)
		set(LIBVPX_MAKECOMMAND "mingw32-make")
	else()
		set(LIBVPX_MAKECOMMAND "make")
	endif()

	cmake_host_system_information(RESULT LIBVPX_JOBS QUERY NUMBER_OF_LOGICAL_CORES)
	set(LIBVPX_ENV)
	set(LIBVPX_TARGET_ARG)
	if(CMAKE_CROSSCOMPILING AND MINGW)
		if(CMAKE_SIZEOF_VOID_P EQUAL 8)
			set(LIBVPX_TARGET_ARG "--target=x86_64-win64-gcc")
		else()
			set(LIBVPX_TARGET_ARG "--target=x86-win32-gcc")
		endif()
		string(REGEX REPLACE "gcc(\\.exe)?$" "" LIBVPX_CROSS_PREFIX "${CMAKE_C_COMPILER}")
		set(LIBVPX_ENV "${CMAKE_COMMAND}" -E env "CROSS=${LIBVPX_CROSS_PREFIX}")
	endif()

	# libvpx configure script does CPU detection. So lets just
	# call it instead of trying to do all that in CMake.
	ExternalProject_Add(libvpx
		PREFIX "${libvpx_BINARY_DIR}"
		SOURCE_DIR "${libvpx_SOURCE_DIR}"
		BINARY_DIR "${libvpx_BINARY_DIR}"
		CONFIGURE_COMMAND ${LIBVPX_ENV} sh "${libvpx_SOURCE_DIR}/configure"
		${LIBVPX_TARGET_ARG}
		--enable-vp8 --disable-vp9 --disable-vp8-decoder
		--disable-examples --disable-tools --disable-docs
		--disable-webm-io --disable-libyuv --disable-unit-tests
		BUILD_COMMAND ${LIBVPX_ENV} "${LIBVPX_MAKECOMMAND}" "-j${LIBVPX_JOBS}"
		BUILD_BYPRODUCTS "${libvpx_BINARY_DIR}/libvpx.a"
		INSTALL_COMMAND ""
		USES_TERMINAL_CONFIGURE ON
		USES_TERMINAL_BUILD ON
	)

	add_library(libvpx::libvpx STATIC IMPORTED GLOBAL)
	add_dependencies(libvpx::libvpx libvpx)
	set_target_properties(
		libvpx::libvpx
		PROPERTIES
		IMPORTED_LOCATION "${libvpx_BINARY_DIR}/libvpx.a"
		INTERFACE_INCLUDE_DIRECTORIES "${libvpx_SOURCE_DIR}"
	)
endif()
