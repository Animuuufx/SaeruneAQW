// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.mobile.HoldRun

package liteAssets.mobile
{
    import flash.display.MovieClip;
    import flash.display.Stage;
    import flash.display.DisplayObject;
    import flash.display.DisplayObjectContainer;
    import flash.events.MouseEvent;
    import flash.events.Event;
    import flash.geom.Point;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import flash.text.*;
    import flash.utils.*;

    public class HoldRun 
    {

        private static const HOLD_MS:int = 200;
        private static const HOLD_DIST_SQ:int = 100;
        private static const NEAR_SQ:int = 64;
        private static const RESUME_SQ:int = 0x0100;
        private static const WALK_AREA:String = "btnWalkingArea";
        private static var game:MovieClip;
        private static var stage:Stage;
        private static var on:Boolean = false;
        private static var down:Boolean = false;
        private static var holding:Boolean = false;
        private static var own:Boolean = false;
        private static var eating:Boolean = false;
        private static var sx:Number = 0;
        private static var sy:Number = 0;
        private static var fx:Number = 0;
        private static var fy:Number = 0;
        private static var t0:int = 0;
        private static var runSet:Boolean = false;
        private static var runMoving:Boolean = false;
        private static var mapName:String;
        private static var mapAvatar:Object;


        public static function start(_arg_1:MovieClip):void
        {
            stop();
            if (((_arg_1 == null) || (_arg_1.stage == null)))
            {
                return;
            };
            game = _arg_1;
            stage = _arg_1.stage;
            on = true;
            stage.addEventListener(MouseEvent.MOUSE_DOWN, onDown, true, 0, true);
        }

        public static function stop():void
        {
            if (stage != null)
            {
                stage.removeEventListener(MouseEvent.MOUSE_DOWN, onDown, true);
                stage.removeEventListener(MouseEvent.CLICK, eat, true);
            };
            endTrack();
            eating = false;
            on = false;
            stage = null;
            game = null;
        }

        private static function isWalkArea(_arg_1:DisplayObject):Boolean
        {
            var _local_2:DisplayObject = _arg_1;
            while (_local_2 != null)
            {
                if (_local_2.name == WALK_AREA)
                {
                    return (true);
                };
                _local_2 = _local_2.parent;
            };
            return (false);
        }

        private static function onOwnAvatar(_arg_1:DisplayObject):Boolean
        {
            var _local_2:DisplayObjectContainer;
            try
            {
                _local_2 = (game.world.myAvatar.pMC as DisplayObjectContainer);
                return ((!(_local_2 == null)) && ((_arg_1 == _local_2) || (_local_2.contains(_arg_1))));
            }
            catch(e:Error)
            {
            };
            return (false);
        }

        private static function blocked():Boolean
        {
            var ui:MovieClip;
            var p:MovieClip;
            var w:* = undefined;
            try
            {
                ui = game.ui;
                p = ui.mcPopup;
                if (((((!(p == null)) && (p.visible)) && (p.currentFrame > 1)) && (!(p.currentLabel == "Idle"))))
                {
                    return (true);
                };
                if (((!(ui.ModalStack == null)) && (ui.ModalStack.numChildren > 0)))
                {
                    return (true);
                };
                if ((stage.focus is TextField))
                {
                    return (true);
                };
                w = game.world;
                if (((((w == null) || (w.bitWalk == false)) || (w.myAvatar == null)) || (w.myAvatar.pMC == null)))
                {
                    return (true);
                };
            }
            catch(e:Error)
            {
                return (true);
            };
            return (false);
        }

        private static function onDown(_arg_1:MouseEvent):void
        {
            if ((((!(on)) || (down)) || (!(Mobile.active))))
            {
                return;
            };
            var _local_2:DisplayObject = DisplayObject(_arg_1.target);
            var _local_3:Boolean;
            if (!isWalkArea(_local_2))
            {
                if (!onOwnAvatar(_local_2))
                {
                    return;
                };
                _local_3 = true;
            };
            if (blocked())
            {
                return;
            };
            var _local_4:Object = game.world;
            mapName = _local_4.strMapName;
            mapAvatar = _local_4.myAvatar.pMC;
            down = true;
            holding = false;
            own = _local_3;
            sx = _arg_1.stageX;
            sy = _arg_1.stageY;
            fx = sx;
            fy = sy;
            t0 = getTimer();
            stage.addEventListener(MouseEvent.MOUSE_MOVE, onMove, false, 0, true);
            stage.addEventListener(MouseEvent.MOUSE_UP, onUp, false, 0, true);
            stage.addEventListener(Event.ENTER_FRAME, onFrame, false, 0, true);
            stage.addEventListener(Event.DEACTIVATE, onDeactivate, false, 0, true);
        }

        private static function onMove(_arg_1:MouseEvent):void
        {
            var _local_2:Number;
            var _local_3:Number;
            if (!down)
            {
                return;
            };
            fx = _arg_1.stageX;
            fy = _arg_1.stageY;
            if (!holding)
            {
                _local_2 = (fx - sx);
                _local_3 = (fy - sy);
                if (((_local_2 * _local_2) + (_local_3 * _local_3)) < HOLD_DIST_SQ)
                {
                    return;
                };
                if (!valid())
                {
                    endTrack();
                    return;
                };
                holding = true;
                runMoving = true;
            };
        }

        private static function onFrame(_arg_1:Event):void
        {
            if (!down)
            {
                return;
            };
            if (!valid())
            {
                endTrack();
                return;
            };
            if (!holding)
            {
                if (((own) || ((getTimer() - t0) < HOLD_MS)))
                {
                    return;
                };
                holding = true;
                runMoving = true;
            };
            steerToFinger();
        }

        private static function onUp(_arg_1:MouseEvent):void
        {
            if (!down)
            {
                return;
            };
            var _local_2:Boolean = holding;
            var _local_3:Stage = stage;
            endTrack();
            if (!_local_2)
            {
                return;
            };
            eating = true;
            _local_3.addEventListener(MouseEvent.CLICK, eat, true, int.MAX_VALUE, true);
            _local_3.addEventListener(Event.ENTER_FRAME, stopEatFrame, false, 0, true);
        }

        private static function onDeactivate(_arg_1:Event):void
        {
            endTrack();
        }

        private static function valid():Boolean
        {
            if (((!(Mobile.active)) || (blocked())))
            {
                return (false);
            };
            var _local_1:Object = game.world;
            return ((_local_1.strMapName == mapName) && (_local_1.myAvatar.pMC == mapAvatar));
        }

        private static function steerToFinger():void
        {
            var _local_1:Object = game.world;
            var _local_2:Point = _local_1.CHARS.localToGlobal(new Point(_local_1.myAvatar.pMC.x, _local_1.myAvatar.pMC.y));
            var _local_3:Number = (fx - _local_2.x);
            var _local_4:Number = (fy - _local_2.y);
            var _local_5:Number = ((_local_3 * _local_3) + (_local_4 * _local_4));
            if (_local_5 <= NEAR_SQ)
            {
                runMoving = false;
            }
            else
            {
                if (_local_5 >= RESUME_SQ)
                {
                    runMoving = true;
                };
            };
            runSet = true;
            if (runMoving)
            {
                MoveInput.setRun(true, _local_3, _local_4);
            }
            else
            {
                MoveInput.setRun(true, 0, 0);
            };
        }

        private static function eat(_arg_1:MouseEvent):void
        {
            _arg_1.stopImmediatePropagation();
            stopEat();
        }

        private static function stopEatFrame(_arg_1:Event):void
        {
            stopEat();
        }

        private static function stopEat():void
        {
            if (!eating)
            {
                return;
            };
            eating = false;
            if (stage == null)
            {
                return;
            };
            stage.removeEventListener(MouseEvent.CLICK, eat, true);
            stage.removeEventListener(Event.ENTER_FRAME, stopEatFrame);
        }

        private static function endTrack():void
        {
            down = false;
            holding = false;
            own = false;
            runMoving = false;
            if (runSet)
            {
                runSet = false;
                MoveInput.setRun(false);
            };
            if (stage == null)
            {
                return;
            };
            stage.removeEventListener(MouseEvent.MOUSE_MOVE, onMove);
            stage.removeEventListener(MouseEvent.MOUSE_UP, onUp);
            stage.removeEventListener(Event.ENTER_FRAME, onFrame);
            stage.removeEventListener(Event.DEACTIVATE, onDeactivate);
        }


    }
}//package liteAssets.mobile

