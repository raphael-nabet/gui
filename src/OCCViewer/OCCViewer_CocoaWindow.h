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

#ifndef OCCVIEWER_COCOAWINDOW_H
#define OCCVIEWER_COCOAWINDOW_H

#ifdef __APPLE__

#include <Cocoa_Window.hxx>

#include <QPointer>
#include <QWidget>

// Cocoa_Window::Size() is in points but OCCT renders in physical pixels (x2 on
// Retina): report the size in pixels, as WNT_Window and Xw_Window do.
class OCCViewer_CocoaWindow : public Cocoa_Window
{
public:
  OCCViewer_CocoaWindow( NSView* theView, QWidget* theWidget )
  : Cocoa_Window( theView ), myWidget( theWidget ) {}

  virtual void Size( Standard_Integer& theWidth, Standard_Integer& theHeight ) const override
  {
    Cocoa_Window::Size( theWidth, theHeight );
    const double aRatio = myWidget.isNull() ? 1.0 : myWidget->devicePixelRatioF();
    theWidth  = qRound( theWidth  * aRatio );
    theHeight = qRound( theHeight * aRatio );
  }

private:
  QPointer<QWidget> myWidget;
};

#endif // __APPLE__

#endif
