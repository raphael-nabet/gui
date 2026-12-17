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

#include "MacOSTools.h"

#include <QCoreApplication>
#include <QtGlobal>
#include <QMouseEvent>
#include <QPointer>
#include <QTimer>
#include <QWheelEvent>
#include <QWidget>

#import <AppKit/AppKit.h>

namespace
{
  NSWindow* nativeWindow( const QWidget* w )
  {
    const WId anId = w ? w->internalWinId() : 0;
    return anId ? [reinterpret_cast<NSView*>( anId ) window] : nil;
  }

  // Parent window of a non-modal window or dialog (transient window on Linux)
  QWidget* parentWindow( QWidget* w )
  {
    if ( !w || !w->isWindow() || !w->isVisible() || w->isModal() || !w->parentWidget() )
      return 0;

    const Qt::WindowType aType = w->windowType();
    if ( ( aType != Qt::Window && aType != Qt::Dialog ) || ( w->windowFlags() & Qt::WindowStaysOnTopHint ) )
      return 0;

    QWidget* aParent = w->parentWidget()->window();
    return aParent != w && aParent->isVisible() ? aParent : 0;
  }

  void attach( QWidget* w )
  {
    NSWindow* aChild  = nativeWindow( w );
    NSWindow* aParent = nativeWindow( parentWindow( w ) );
    if ( !aChild || !aParent || aChild == aParent || [aChild parentWindow] == aParent )
      return;
    if ( ![aChild isVisible] || ![aParent isVisible] )
      return;
    for ( NSWindow* aWin = aParent; aWin; aWin = [aWin parentWindow] )
      if ( aWin == aChild )
        return;

    [[aChild parentWindow] removeChildWindow: aChild];
    [aParent addChildWindow: aChild ordered: NSWindowAbove];
  }

  void detach( QWidget* w )
  {
    NSWindow* aChild = nativeWindow( w );
    [[aChild parentWindow] removeChildWindow: aChild];
  }

  class ChildWindowsFilter : public QObject
  {
  public:
    ChildWindowsFilter( QObject* theParent ) : QObject( theParent )
    {
      setObjectName( "MacOSTools_ChildWindowsFilter" );
    }

  protected:
    bool eventFilter( QObject* o, QEvent* e ) override
    {
      const QEvent::Type aType = e->type();
      if ( ( aType == QEvent::Show || aType == QEvent::Hide ) && o->isWidgetType() &&
           static_cast<QWidget*>( o )->isWindow() )
      {
        QWidget* w = static_cast<QWidget*>( o );
        if ( aType == QEvent::Hide )
          detach( w );
        else
        {
          // the native window is shown after QEvent::Show
          QPointer<QWidget> aWidget( w );
          QTimer::singleShot( 0, this, [aWidget]() { if ( aWidget ) attach( aWidget ); } );
        }
      }
      return QObject::eventFilter( o, e );
    }
  };

  QPointF scaled( const QPointF& thePos, const double theFactor )
  {
    return QPointF( thePos.x() * theFactor, thePos.y() * theFactor );
  }
}

void MacOSTools::installChildWindowsFilter()
{
  // SALOME_MACOS_NO_CHILD_WINDOWS=1: dialogs independent of their parent (previous behaviour)
  if ( !qgetenv( "SALOME_MACOS_NO_CHILD_WINDOWS" ).isEmpty() )
    return;

  QCoreApplication* app = QCoreApplication::instance();
  if ( app && !app->findChild<QObject*>( "MacOSTools_ChildWindowsFilter", Qt::FindDirectChildrenOnly ) )
    app->installEventFilter( new ChildWindowsFilter( app ) );
}

MacOSTools::ScaledEvent::ScaledEvent()
: myCopy( 0 )
{
}

MacOSTools::ScaledEvent::~ScaledEvent()
{
  delete myCopy;
}

QEvent* MacOSTools::ScaledEvent::scale( QEvent* e, const QWidget* w, bool toMultiply )
{
  double aFactor = w ? w->devicePixelRatioF() : 1.0;
  if ( qFuzzyCompare( aFactor, 1.0 ) )
    return e;
  if ( !toMultiply )
    aFactor = 1.0 / aFactor;

  QEvent* aCopy = 0;
  switch ( e->type() )
  {
    case QEvent::MouseButtonPress:
    case QEvent::MouseButtonRelease:
    case QEvent::MouseMove:
    case QEvent::MouseButtonDblClick:
    {
      QMouseEvent* me = static_cast<QMouseEvent*>( e );
      aCopy = new QMouseEvent( me->type(), scaled( me->localPos(), aFactor ), scaled( me->globalPos(), aFactor ),
                               me->button(), me->buttons(), me->modifiers() );
      break;
    }
    case QEvent::Wheel:
    {
      QWheelEvent* we = static_cast<QWheelEvent*>( e );
      aCopy = new QWheelEvent( scaled( we->posF(), aFactor ), we->globalPosF(), we->pixelDelta(), we->angleDelta(),
                               we->buttons(), we->modifiers(), we->phase(), we->inverted(), we->source() );
      break;
    }
    default:
      return e;
  }

  delete myCopy;
  myCopy = aCopy;
  return aCopy;
}
