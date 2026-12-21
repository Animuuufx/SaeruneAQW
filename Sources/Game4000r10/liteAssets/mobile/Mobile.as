// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.mobile.Mobile

package liteAssets.mobile
{
    import flash.display.MovieClip;
    import flash.events.EventDispatcher;
    import flash.display.Stage;
    import flash.events.Event;
    import flash.events.*;
    import flash.system.*;

    public class Mobile 
    {

        public static var game:MovieClip;
        public static const events:EventDispatcher = new EventDispatcher();
        private static var _active:Boolean = false;
        private static var hudOn:Boolean = false;
        private static var hud:MobileHUD;
        private static var pxPerMm:Number = 0;
        private static var mmStage:Stage;
        private static const SIZES:Array = [1, 0.9, 0.8, 0.7, 0.6, 0.5, 1.2, 1.1];


        public static function init(_arg_1:MovieClip):void
        {
            game = _arg_1;
            _active = compute();
            QtyTouch.init(_arg_1);
        }

        public static function get isAIR():Boolean
        {
            return (Security.sandboxType == "application");
        }

        public static function get isTouchDevice():Boolean
        {
            return ((isAIR) || (Capabilities.touchscreenType == TouchscreenType.FINGER));
        }

        public static function get mode():String
        {
            var _local_1:String = (((!(game == null)) && (!(game.litePreference == null))) ? game.litePreference.data.sTouchMode : null);
            return (((_local_1 == "on") || (_local_1 == "off")) ? _local_1 : "auto");
        }

        public static function setMode(_arg_1:String):void
        {
            if (((!(_arg_1 == "on")) && (!(_arg_1 == "off"))))
            {
                _arg_1 = "auto";
            };
            if (((!(game == null)) && (!(game.litePreference == null))))
            {
                game.litePreference.data.sTouchMode = _arg_1;
                try
                {
                    game.litePreference.flush();
                }
                catch(e:Error)
                {
                };
            };
            var _local_2:Boolean = _active;
            _active = compute();
            if (_local_2 != _active)
            {
                events.dispatchEvent(new Event(Event.CHANGE));
            };
        }

        public static function get active():Boolean
        {
            return (_active);
        }

        public static function get useDropTray():Boolean
        {
            if (!_active)
            {
                return (false);
            };
            try
            {
                return (!(game.litePreference.data.dOptions["classicDropsMobile"] == true));
            }
            catch(e:Error)
            {
            };
            return (true);
        }

        public static function touchPx(_arg_1:Number=9):int
        {
            if (((!(isTouchDevice)) && (!((mode == "on") && (!(Capabilities.touchscreenType == TouchscreenType.NONE))))))
            {
                return (44);
            };
            var _local_2:Number = ((pxPerMm > 0) ? pxPerMm : measure());
            if (!(_local_2 > 0))
            {
                return (44);
            };
            return (Math.min(96, Math.max(44, Math.round((_arg_1 * _local_2)))));
        }

        public static function physPx(_arg_1:Number):Number
        {
            if (((!(isTouchDevice)) && (!((mode == "on") && (!(Capabilities.touchscreenType == TouchscreenType.NONE))))))
            {
                return (0);
            };
            var _local_2:Number = ((pxPerMm > 0) ? pxPerMm : measure());
            return ((_local_2 > 0) ? (_arg_1 * _local_2) : 0);
        }

        private static function measure():Number
        {
            var _local_1:Stage = ((game != null) ? game.stage : null);
            if (_local_1 != mmStage)
            {
                if (mmStage != null)
                {
                    mmStage.removeEventListener(Event.RESIZE, onResize);
                };
                mmStage = _local_1;
                if (_local_1 != null)
                {
                    _local_1.addEventListener(Event.RESIZE, onResize, false, 0, true);
                };
            };
            var _local_2:Number = 0;
            var _local_3:Number = 0;
            if (_local_1 != null)
            {
                try
                {
                    _local_2 = _local_1.fullScreenWidth;
                    _local_3 = _local_1.fullScreenHeight;
                }
                catch(e:Error)
                {
                };
                if (!((_local_2 > 0) && (_local_3 > 0)))
                {
                    _local_2 = _local_1.stageWidth;
                    _local_3 = _local_1.stageHeight;
                };
            };
            if (!((_local_2 > 0) && (_local_3 > 0)))
            {
                _local_2 = Capabilities.screenResolutionX;
                _local_3 = Capabilities.screenResolutionY;
            };
            var _local_4:Number = Math.min((Math.max(_local_2, _local_3) / 960), (Math.min(_local_2, _local_3) / 550));
            if (((!(_local_4 > 0)) || (!(Capabilities.screenDPI > 0))))
            {
                return (0);
            };
            var _local_5:Number = ((Capabilities.screenDPI / 25.4) / _local_4);
            if (_local_1 != null)
            {
                pxPerMm = _local_5;
            };
            return (_local_5);
        }

        private static function onResize(_arg_1:Event):void
        {
            pxPerMm = 0;
        }

        public static function hudStart():void
        {
            QtyTouch.init(game);
            hudOn = true;
            events.removeEventListener(Event.CHANGE, onChange);
            events.addEventListener(Event.CHANGE, onChange);
            syncHud();
        }

        public static function hudStop():void
        {
            hudOn = false;
            events.removeEventListener(Event.CHANGE, onChange);
            syncHud();
        }

        private static function onChange(_arg_1:Event):void
        {
            syncHud();
        }

        public static function syncHud():void
        {
            if (((hudOn) && (_active)))
            {
                if (hud == null)
                {
                    try
                    {
                        hud = new MobileHUD(game);
                    }
                    catch(e:Error)
                    {
                        hud = null;
                    };
                };
            }
            else
            {
                if (hud != null)
                {
                    hud.destroy();
                    hud = null;
                };
            };
            if (((hudOn) && (_active)))
            {
                HoldRun.start(game);
                LongPress.start(game);
                ActBarTouch.start(game);
                MapTargets.start(game);
            }
            else
            {
                HoldRun.stop();
                LongPress.stop();
                ActBarTouch.stop();
                MapTargets.stop();
            };
            if (hudOn)
            {
                ActionPad.start(game);
            }
            else
            {
                ActionPad.stop();
            };
        }

        public static function get uiScale():Number
        {
            var _local_1:Number = 1;
            try
            {
                _local_1 = Number(game.litePreference.data.nMobileUI);
            }
            catch(e:Error)
            {
            };
            return (((_local_1 >= 0.5) && (_local_1 <= 1.2)) ? _local_1 : 1);
        }

        public static function sizeLabel():String
        {
            return (("Mobile UI Size: " + Math.round((uiScale * 100))) + "%");
        }

        public static function cycleSize():String
        {
            var _local_1:Number = SIZES[((SIZES.indexOf(uiScale) + 1) % SIZES.length)];
            if (((!(game == null)) && (!(game.litePreference == null))))
            {
                game.litePreference.data.nMobileUI = _local_1;
                try
                {
                    game.litePreference.flush();
                }
                catch(e:Error)
                {
                };
            };
            if (hud != null)
            {
                hud.destroy();
                hud = null;
            };
            ActionPad.stop();
            syncHud();
            return (sizeLabel());
        }

        private static function compute():Boolean
        {
            var _local_1:String = mode;
            return ((_local_1 == "on") || ((_local_1 == "auto") && (isTouchDevice)));
        }


    }
}//package liteAssets.mobile

