# glm - header-only C++ math library (wf-config and Wayfire need it).
# Only the headers are installed; the CMake package files are not needed.
install -d /usr/include
cp -r glm /usr/include/
find /usr/include/glm -name 'CMakeLists.txt' -delete
