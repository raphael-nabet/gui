# Copyright (C) 2026  CEA, EDF, OPEN CASCADE
#
# This library is free software; you can redistribute it and/or
# modify it under the terms of the GNU Lesser General Public
# License as published by the Free Software Foundation; either
# version 2.1 of the License, or (at your option) any later version.
#
# This library is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
# Lesser General Public License for more details.
#
# You should have received a copy of the GNU Lesser General Public
# License along with this library; if not, write to the Free Software
# Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA  02111-1307 USA
#
# See http://www.salome-platform.org/ or email : webmaster.salome@opencascade.com
#

# macOS only module (see src/CMakeLists.txt)

INCLUDE(UseQtExt)

INCLUDE_DIRECTORIES(${QT_INCLUDES})
ADD_DEFINITIONS(${QT_DEFINITIONS})

SET(MacOSTools_HEADERS MacOSTools.h)
SET(MacOSTools_SOURCES MacOSTools.mm)
SET_SOURCE_FILES_PROPERTIES(MacOSTools.mm PROPERTIES COMPILE_FLAGS "-x objective-c++")

ADD_LIBRARY(MacOSTools ${MacOSTools_SOURCES})
TARGET_LINK_LIBRARIES(MacOSTools ${QT_LIBRARIES} "-framework AppKit")
INSTALL(TARGETS MacOSTools EXPORT ${PROJECT_NAME}TargetGroup DESTINATION ${SALOME_INSTALL_LIBS})

INSTALL(FILES ${MacOSTools_HEADERS} DESTINATION ${SALOME_INSTALL_HEADERS})
