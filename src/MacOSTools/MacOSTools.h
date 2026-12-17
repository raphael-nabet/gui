// Copyright (C) 2026  CEA, EDF, OPEN CASCADE
//
// This library is free software; you can redistribute it and/or
// modify it under the terms of the GNU Lesser General Public
// License as published by the Free Software Foundation; either
// version 2.1 of the License, or (at your option) any later version.
//
// This library is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
// Lesser General Public License for more details.
//
// You should have received a copy of the GNU Lesser General Public
// License along with this library; if not, write to the Free Software
// Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA  02111-1307 USA
//
// See http://www.salome-platform.org/ or email : webmaster.salome@opencascade.com
//

#ifndef MACOSTOOLS_H
#define MACOSTOOLS_H

class QEvent;
class QWidget;

// macOS only tools
namespace MacOSTools
{
  // Keeps the non-modal dialogs above their parent window, as on Linux
  // (SALOME_MACOS_NO_CHILD_WINDOWS=1 restores the previous behaviour).
  void installChildWindowsFilter();

  // Mouse/wheel event converted to the physical pixels of the widget's screen
  // (coordinates expected by OCCT). The copy is deleted with this object.
  class ScaledEvent
  {
  public:
    ScaledEvent();
    ~ScaledEvent();

    QEvent* scale( QEvent*, const QWidget*, bool toMultiply = true );

  private:
    ScaledEvent( const ScaledEvent& ) = delete;
    ScaledEvent& operator=( const ScaledEvent& ) = delete;

    QEvent* myCopy;
  };
}

#endif
