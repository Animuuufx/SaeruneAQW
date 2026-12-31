// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.mobile.LongPress

package liteAssets.mobile
{
    import flash.display.MovieClip;
    import flash.display.Stage;
    import flash.display.DisplayObject;
    import flash.utils.Timer;
    import flash.utils.Dictionary;
    import flash.events.MouseEvent;
    import flash.events.Event;
    import flash.events.TimerEvent;
    import flash.display.*;
    import flash.events.*;
    import flash.utils.*;

    public class LongPress 
    {

        private static const HOLD_MS:int = 500;
        private static const MOVE_DIST_SQ:int = 100;
        private static const WALK_AREA:String = "btnWalkingArea";
        private static var game:MovieClip;
        private static var stage:Stage;
        private static var ui:DisplayObject;
        private static var timer:Timer;
        private static var down:Boolean = false;
        private static var fired:Boolean = false;
        private static var eating:Boolean = false;
        private static var target:DisplayObject;
        private static var tapped:DisplayObject;
        private static var sx:Number = 0;
        private static var sy:Number = 0;
        private static var skipped:Dictionary = new Dictionary(true);


        public static function skip(_arg_1:DisplayObject):void
        {
            if (_arg_1 != null)
            {
                skipped[_arg_1] = true;
            };
        }

        public static function start(_arg_1:MovieClip):void
        {
            stop();
            if ((((_arg_1 == null) || (_arg_1.stage == null)) || (_arg_1.ui == null)))
            {
                return;
            };
            game = _arg_1;
            stage = _arg_1.stage;
            ui = _arg_1.ui;
            stage.addEventListener(MouseEvent.MOUSE_DOWN, onDown, true, 0, true);
        }

        public static function stop():void
        {
            if (stage != null)
            {
                stage.removeEventListener(MouseEvent.MOUSE_DOWN, onDown, true);
                stage.removeEventListener(MouseEvent.CLICK, eat, true);
                stage.removeEventListener(Event.ENTER_FRAME, stopEatFrame);
                stage.removeEventListener(Event.ENTER_FRAME, onTapOut);
            };
            tapped = null;
            if (fired)
            {
                hover(target, false);
            };
            endTrack();
            eating = false;
            stage = null;
            game = null;
            ui = null;
        }

        private static function inUi(_arg_1:DisplayObject):Boolean
        {
            var _local_2:Boolean;
            var _local_3:DisplayObject = _arg_1;
            while (_local_3 != null)
            {
                if ((((_local_3.name == WALK_AREA) || (_local_3 is MobileHUD)) || (skipped[_local_3])))
                {
                    return (false);
                };
                if (_local_3 == ui)
                {
                    _local_2 = true;
                };
                _local_3 = _local_3.parent;
            };
            return (_local_2);
        }

        private static function onDown(_arg_1:MouseEvent):void
        {
            if (!Mobile.active)
            {
                return;
            };
            if (down)
            {
                if (fired)
                {
                    hover(target, false);
                };
                endTrack();
            };
            var _local_2:DisplayObject = (_arg_1.target as DisplayObject);
            if (((_local_2 == null) || (!(inUi(_local_2)))))
            {
                return;
            };
            target = _local_2;
            down = true;
            fired = false;
            sx = _arg_1.stageX;
            sy = _arg_1.stageY;
            if (timer == null)
            {
                timer = new Timer(HOLD_MS, 1);
                timer.addEventListener(TimerEvent.TIMER_COMPLETE, onFire);
            };
            timer.reset();
            timer.start();
            stage.addEventListener(MouseEvent.MOUSE_DOWN, onDownDone, false, int.MIN_VALUE, true);
            stage.addEventListener(Event.ENTER_FRAME, onDownDone, false, 0, true);
            stage.addEventListener(Event.DEACTIVATE, onDeactivate, false, 0, true);
        }

        private static function onDownDone(_arg_1:Event):void
        {
            if (stage == null)
            {
                return;
            };
            stage.removeEventListener(MouseEvent.MOUSE_DOWN, onDownDone);
            stage.removeEventListener(Event.ENTER_FRAME, onDownDone);
            if (!down)
            {
                return;
            };
            stage.addEventListener(MouseEvent.MOUSE_MOVE, onMove, false, 0, true);
            stage.addEventListener(MouseEvent.MOUSE_UP, onUp, false, 0, true);
        }

        private static function onMove(_arg_1:MouseEvent):void
        {
            if (((!(down)) || (fired)))
            {
                return;
            };
            var _local_2:Number = (_arg_1.stageX - sx);
            var _local_3:Number = (_arg_1.stageY - sy);
            if (((((_local_2 * _local_2) + (_local_3 * _local_3)) >= MOVE_DIST_SQ) || (TouchScroll.dragging)))
            {
                endTrack();
            };
        }

        private static function onFire(_arg_1:TimerEvent):void
        {
            if (((!(down)) || (fired)))
            {
                return;
            };
            if (((((!(Mobile.active)) || (TouchScroll.dragging)) || (target == null)) || (target.stage == null)))
            {
                endTrack();
                return;
            };
            fired = true;
            hover(target, true);
        }

        private static function onUp(_arg_1:MouseEvent):void
        {
            if (!down)
            {
                return;
            };
            var _local_2:Boolean = fired;
            var _local_3:Stage = stage;
            var _local_4:DisplayObject = target;
            if (_local_2)
            {
                hover(_local_4, false);
            };
            endTrack();
            if (!_local_2)
            {
                if (!inBar(_local_4))
                {
                    return;
                };
                tapped = _local_4;
                _local_3.addEventListener(Event.ENTER_FRAME, onTapOut, false, 0, true);
                return;
            };
            eating = true;
            _local_3.addEventListener(MouseEvent.CLICK, eat, true, int.MAX_VALUE, true);
            _local_3.addEventListener(Event.ENTER_FRAME, stopEatFrame, false, 0, true);
        }

        private static function onDeactivate(_arg_1:Event):void
        {
            if (fired)
            {
                hover(target, false);
            };
            endTrack();
        }

        private static function inBar(_arg_1:DisplayObject):Boolean
        {
            var _local_2:DisplayObject;
            try
            {
                _local_2 = (game.ui.mcInterface as DisplayObject);
            }
            catch(err:Error)
            {
            };
            var _local_3:DisplayObject = _arg_1;
            while (((!(_local_2 == null)) && (!(_local_3 == null))))
            {
                if (_local_3 == _local_2)
                {
                    return (true);
                };
                _local_3 = _local_3.parent;
            };
            return (false);
        }

        private static function onTapOut(_arg_1:Event):void
        {
            _arg_1.currentTarget.removeEventListener(Event.ENTER_FRAME, onTapOut);
            var _local_2:DisplayObject = tapped;
            tapped = null;
            if ((((!(_local_2 == null)) && (!(_local_2.stage == null))) && (!(down))))
            {
                hover(_local_2, false);
            };
        }

        private static function hover(_arg_1:DisplayObject, _arg_2:Boolean):void
        {
            var _local_7:int;
            if (_arg_1 == null)
            {
                return;
            };
            var _local_3:Array = [];
            var _local_4:DisplayObject = _arg_1;
            while (_local_4 != null)
            {
                _local_3.push(_local_4);
                if (_local_4 == ui) break;
                _local_4 = _local_4.parent;
            };
            var _local_5:String = ((_arg_2) ? MouseEvent.ROLL_OVER : MouseEvent.ROLL_OUT);
            var _local_6:String = ((_arg_2) ? MouseEvent.MOUSE_OVER : MouseEvent.MOUSE_OUT);
            if (_arg_2)
            {
                _local_7 = (_local_3.length - 1);
                while (_local_7 >= 0)
                {
                    fire(_local_3[_local_7], _local_5, _local_6);
                    _local_7--;
                };
            }
            else
            {
                _local_7 = 0;
                while (_local_7 < _local_3.length)
                {
                    fire(_local_3[_local_7], _local_5, _local_6);
                    _local_7++;
                };
            };
        }

        private static function fire(_arg_1:DisplayObject, _arg_2:String, _arg_3:String):void
        {
            try
            {
                _arg_1.dispatchEvent(new MouseEvent(_arg_2, false, false, _arg_1.mouseX, _arg_1.mouseY));
                _arg_1.dispatchEvent(new MouseEvent(_arg_3, false, false, _arg_1.mouseX, _arg_1.mouseY));
            }
            catch(err:Error)
            {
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
            fired = false;
            target = null;
            if (timer != null)
            {
                timer.stop();
            };
            if (stage == null)
            {
                return;
            };
            stage.removeEventListener(MouseEvent.MOUSE_DOWN, onDownDone);
            stage.removeEventListener(Event.ENTER_FRAME, onDownDone);
            stage.removeEventListener(MouseEvent.MOUSE_MOVE, onMove);
            stage.removeEventListener(MouseEvent.MOUSE_UP, onUp);
            stage.removeEventListener(Event.DEACTIVATE, onDeactivate);
        }


    }
}//package liteAssets.mobile

