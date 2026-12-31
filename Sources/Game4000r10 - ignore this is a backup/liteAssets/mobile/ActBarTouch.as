// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.mobile.ActBarTouch

package liteAssets.mobile
{
    import flash.display.MovieClip;
    import flash.utils.Timer;
    import flash.display.DisplayObject;
    import flash.events.TimerEvent;
    import flash.geom.Rectangle;
    import flash.display.Shape;
    import flash.display.*;
    import flash.events.*;
    import flash.utils.*;

    public class ActBarTouch 
    {

        private static const PAD_NAME:String = "__abPad";
        private static const PITCH:Number = 45;
        private static const SLOTS:int = 6;
        private static var bar:MovieClip;
        private static var game:MovieClip;
        private static var timer:Timer;
        private static var keys:Array = [];


        public static function start(g:MovieClip):void
        {
            stop();
            if (((g == null) || (g.ui == null)))
            {
                return;
            };
            game = g;
            try
            {
                bar = (g.ui.mcInterface.actBar as MovieClip);
            }
            catch(e:Error)
            {
                bar = null;
            };
            if (bar == null)
            {
                return;
            };
            timer = new Timer(400);
            timer.addEventListener(TimerEvent.TIMER, onTick);
            timer.start();
            sync();
        }

        public static function stop():void
        {
            var _local_1:int;
            var _local_2:MovieClip;
            var _local_3:DisplayObject;
            if (timer != null)
            {
                timer.stop();
                timer.removeEventListener(TimerEvent.TIMER, onTick);
                timer = null;
            };
            if (bar != null)
            {
                _local_1 = 1;
                while (_local_1 <= SLOTS)
                {
                    _local_2 = (bar.getChildByName(("i" + _local_1)) as MovieClip);
                    if (_local_2 != null)
                    {
                        _local_3 = _local_2.getChildByName(PAD_NAME);
                        if (_local_3 != null)
                        {
                            _local_2.removeChild(_local_3);
                        };
                    };
                    _local_1++;
                };
            };
            bar = null;
            game = null;
            keys = [];
        }

        private static function onTick(_arg_1:TimerEvent):void
        {
            var _local_2:MovieClip;
            if (!Mobile.active)
            {
                return;
            };
            if (((bar == null) || (bar.stage == null)))
            {
                _local_2 = null;
                try
                {
                    _local_2 = (game.ui.mcInterface.actBar as MovieClip);
                }
                catch(err:Error)
                {
                };
                if (((_local_2 == null) || (_local_2 == bar)))
                {
                    return;
                };
                bar = _local_2;
            };
            sync();
        }

        private static function sync():void
        {
            var _local_2:MovieClip;
            var _local_3:Number;
            var _local_4:Number;
            var _local_5:DisplayObject;
            var _local_6:Rectangle;
            var _local_7:int;
            var _local_8:String;
            var _local_9:Number;
            var _local_10:Number;
            var _local_11:Shape;
            var _local_12:DisplayObject;
            var _local_13:Rectangle;
            var _local_1:int = 1;
            while (_local_1 <= SLOTS)
            {
                _local_2 = (bar.getChildByName(("i" + _local_1)) as MovieClip);
                if (_local_2 != null)
                {
                    _local_3 = _local_2.scaleX;
                    _local_4 = _local_2.scaleY;
                    if (!((_local_3 == 0) || (_local_4 == 0)))
                    {
                        _local_5 = _local_2.getChildByName(PAD_NAME);
                        _local_6 = null;
                        _local_7 = 0;
                        while (_local_7 < _local_2.numChildren)
                        {
                            _local_12 = _local_2.getChildAt(_local_7);
                            if (_local_12 != _local_5)
                            {
                                _local_13 = _local_12.getBounds(_local_2);
                                if (!((_local_13.width <= 0) || (_local_13.height <= 0)))
                                {
                                    _local_6 = ((_local_6 == null) ? _local_13 : _local_6.union(_local_13));
                                };
                            };
                            _local_7++;
                        };
                        if (_local_6 != null)
                        {
                            _local_8 = ((((((((((_local_3 + ",") + _local_4) + ",") + _local_6.x) + ",") + _local_6.y) + ",") + _local_6.width) + ",") + _local_6.height);
                            if (!((!(_local_5 == null)) && (keys[_local_1] == _local_8)))
                            {
                                keys[_local_1] = _local_8;
                                _local_9 = (_local_6.width * Math.abs(_local_3));
                                _local_10 = (Math.max(0, ((PITCH - _local_9) / 2)) / Math.abs(_local_3));
                                _local_11 = (_local_5 as Shape);
                                if (_local_11 == null)
                                {
                                    _local_11 = new Shape();
                                    _local_11.name = PAD_NAME;
                                    _local_2.addChildAt(_local_11, 0);
                                };
                                _local_11.graphics.clear();
                                _local_11.graphics.beginFill(0, 0);
                                _local_11.graphics.drawRect((_local_6.x - _local_10), _local_6.y, (_local_6.width + (_local_10 * 2)), _local_6.height);
                                _local_11.graphics.endFill();
                            };
                        };
                    };
                };
                _local_1++;
            };
        }


    }
}//package liteAssets.mobile

