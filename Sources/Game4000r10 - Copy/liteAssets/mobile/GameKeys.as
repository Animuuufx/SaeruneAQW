// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.mobile.GameKeys

package liteAssets.mobile
{
    import flash.display.Sprite;
    import flash.display.MovieClip;
    import flash.utils.Timer;
    import flash.display.Stage;
    import flash.display.DisplayObjectContainer;
    import flash.events.Event;
    import flash.display.InteractiveObject;
    import flash.events.TimerEvent;
    import flash.events.MouseEvent;
    import flash.events.TouchEvent;
    import flash.display.*;
    import flash.events.*;
    import flash.ui.*;
    import flash.utils.*;

    public class GameKeys extends Sprite 
    {

        private static const ON:Number = 0.383;
        private static const REPEAT_DELAY:int = 400;
        private static const REPEAT_MS:int = 50;
        private static const EDGE:int = 12;
        private static const BOTTOM:int = 495;
        private static const PREF:String = "mgKeys";
        private static const ROW:Array = [["A", 65], ["S", 83], ["D", 68], ["F", 70], ["Ctrl", 17]];
        public static var firing:Boolean = false;
        private static var inst:GameKeys;
        private static var _active:Boolean = false;
        private static var _on:Boolean = false;
        private static var gameKey:String = null;
        private static var game:MovieClip;
        private static var held:Object = {};
        private static var chars:Object = {
            "32":32,
            "13":13,
            "65":97,
            "83":115,
            "68":100,
            "70":102
        };
        private static var repeat:Timer;
        private static var st:Stage;

        private var pad:Sprite;
        private var toggle:VolumeButton;
        private var bst:Stage;
        private var pressed:uint = 0;
        private var touches:Object = {};
        private var tst:Stage;

        public function GameKeys()
        {
            var _local_5:int;
            var _local_12:int;
            var _local_13:VolumeButton;
            super();
            var _local_1:int = Mobile.touchPx(15);
            var _local_2:int = Mobile.touchPx(10);
            var _local_3:int = Mobile.touchPx(7);
            var _local_4:int = int(Math.max(6, Math.round((_local_2 / 6))));
            _local_5 = (960 - EDGE);
            this.toggle = new VolumeButton(_local_1, _local_3, "Controls", 13);
            this.toggle.x = (_local_5 - _local_1);
            this.toggle.y = (BOTTOM - _local_3);
            this.toggle.addEventListener(MouseEvent.CLICK, this.onToggle, false, 0, true);
            addChild(this.toggle);
            this.pad = new Sprite();
            addChild(this.pad);
            var _local_6:VolumeButton = this.keyBtn("Space", Keyboard.SPACE, _local_1, _local_2, 14);
            _local_6.x = (_local_5 - _local_1);
            _local_6.y = ((this.toggle.y - _local_4) - _local_2);
            var _local_7:VolumeButton = this.keyBtn("Enter", Keyboard.ENTER, _local_1, _local_2, 14);
            _local_7.x = (_local_5 - _local_1);
            _local_7.y = ((_local_6.y - _local_4) - _local_2);
            var _local_8:int = Mobile.touchPx(9);
            var _local_9:int = Math.round((_local_8 * 1.4));
            var _local_10:int = _local_5;
            var _local_11:int = (ROW.length - 1);
            while (_local_11 >= 0)
            {
                _local_12 = ((ROW[_local_11][0] == "Ctrl") ? _local_9 : _local_8);
                _local_10 = (_local_10 - _local_12);
                _local_13 = this.keyBtn(ROW[_local_11][0], ROW[_local_11][1], _local_12, _local_8, 14);
                _local_13.x = _local_10;
                _local_13.y = ((_local_7.y - _local_4) - _local_8);
                _local_10 = (_local_10 - _local_4);
                _local_11--;
            };
            this.pad.visible = false;
        }

        public static function get active():Boolean
        {
            return (_active);
        }

        public static function get controlsOn():Boolean
        {
            return ((_active) && (_on));
        }

        public static function setActive(_arg_1:Boolean, _arg_2:DisplayObjectContainer=null, _arg_3:MovieClip=null):void
        {
            var _local_4:String;
            if (_arg_3 != null)
            {
                game = _arg_3;
            };
            if (((_arg_1) && (_active)))
            {
                _local_4 = frontKey();
                if (_local_4 != gameKey)
                {
                    gameKey = _local_4;
                    applyOn(saved(_local_4));
                };
                return;
            };
            if (_arg_1 == _active)
            {
                return;
            };
            _active = _arg_1;
            MoveInput.stopAll();
            if (_arg_1)
            {
                if (inst == null)
                {
                    inst = new (GameKeys)();
                };
                if (_arg_2 != null)
                {
                    _arg_2.addChild(inst);
                    st = _arg_2.stage;
                };
                if (st != null)
                {
                    st.addEventListener(Event.DEACTIVATE, onDeactivate, false, 0, true);
                };
                gameKey = frontKey();
                applyOn(saved(gameKey));
            }
            else
            {
                if (st != null)
                {
                    st.removeEventListener(Event.DEACTIVATE, onDeactivate);
                };
                releaseAll();
                if (inst != null)
                {
                    inst.endBtn();
                    if (inst.parent != null)
                    {
                        inst.parent.removeChild(inst);
                    };
                };
                gameKey = null;
            };
        }

        private static function frontKey():String
        {
            var _local_1:Object;
            try
            {
                _local_1 = game.world;
                if (_local_1.frontFile != null)
                {
                    return (String(_local_1.frontFile));
                };
                return ("map:" + _local_1.strMapName);
            }
            catch(e:Error)
            {
            };
            return ("?");
        }

        private static function prefs():Object
        {
            var _local_1:Object;
            try
            {
                _local_1 = game.litePreference.data;
                if (_local_1.dOptions == null)
                {
                    _local_1.dOptions = {};
                };
                if (_local_1.dOptions[PREF] == null)
                {
                    _local_1.dOptions[PREF] = {};
                };
                return (_local_1.dOptions[PREF]);
            }
            catch(e:Error)
            {
            };
            return (null);
        }

        private static function saved(_arg_1:String):Boolean
        {
            var _local_2:Object = prefs();
            return ((!(_local_2 == null)) && (_local_2[_arg_1] == true));
        }

        private static function applyOn(_arg_1:Boolean):void
        {
            _on = _arg_1;
            if (inst == null)
            {
                return;
            };
            if (!_arg_1)
            {
                inst.endBtn();
                releaseAll();
            };
            inst.pad.visible = _arg_1;
            inst.toggle.selected = _arg_1;
            inst.toggle.label = ((_arg_1) ? "Hide" : "Controls");
        }

        private static function onDeactivate(_arg_1:Event):void
        {
            if (inst != null)
            {
                inst.endBtn();
            };
            releaseAll();
        }

        public static function steer(_arg_1:Number, _arg_2:Number):void
        {
            if (!_active)
            {
                return;
            };
            setKey(Keyboard.LEFT, (_arg_1 < -(ON)));
            setKey(Keyboard.RIGHT, (_arg_1 > ON));
            setKey(Keyboard.UP, (_arg_2 < -(ON)));
            setKey(Keyboard.DOWN, (_arg_2 > ON));
        }

        private static function setKey(_arg_1:uint, _arg_2:Boolean):void
        {
            var _local_3:InteractiveObject;
            if (_arg_2 == (!(held[_arg_1] == null)))
            {
                return;
            };
            if (_arg_2)
            {
                held[_arg_1] = target();
                fire(KeyboardEvent.KEY_DOWN, _arg_1, held[_arg_1]);
                armRepeat();
            }
            else
            {
                _local_3 = held[_arg_1];
                delete held[_arg_1];
                fire(KeyboardEvent.KEY_UP, _arg_1, _local_3);
            };
        }

        private static function releaseAll():void
        {
            var _local_1:String;
            for (_local_1 in held)
            {
                fire(KeyboardEvent.KEY_UP, uint(_local_1), held[_local_1]);
            };
            held = {};
            if (repeat != null)
            {
                repeat.stop();
            };
        }

        private static function armRepeat():void
        {
            if (repeat == null)
            {
                repeat = new Timer(REPEAT_DELAY);
                repeat.addEventListener(TimerEvent.TIMER, onRepeat, false, 0, true);
            };
            repeat.delay = REPEAT_DELAY;
            repeat.reset();
            repeat.start();
        }

        private static function onRepeat(_arg_1:TimerEvent):void
        {
            var _local_3:String;
            var _local_2:Boolean;
            for (_local_3 in held)
            {
                _local_2 = true;
                fire(KeyboardEvent.KEY_DOWN, uint(_local_3), held[_local_3]);
            };
            if (((!(_local_2)) || (!(_active))))
            {
                repeat.stop();
                return;
            };
            repeat.delay = REPEAT_MS;
        }

        private static function target():InteractiveObject
        {
            if (st == null)
            {
                return (null);
            };
            return ((st.focus != null) ? st.focus : st);
        }

        private static function fire(_arg_1:String, _arg_2:uint, _arg_3:InteractiveObject):void
        {
            if (_arg_3 == null)
            {
                _arg_3 = target();
            };
            if (_arg_3 == null)
            {
                return;
            };
            var _local_4:uint = ((chars[_arg_2] != null) ? uint(chars[_arg_2]) : 0);
            var _local_5:Boolean = ((!(held[Keyboard.CONTROL] == null)) || ((_arg_2 == Keyboard.CONTROL) && (_arg_1 == KeyboardEvent.KEY_DOWN)));
            firing = true;
            MoveInput.synth = true;
            try
            {
                _arg_3.dispatchEvent(new KeyboardEvent(_arg_1, true, false, _local_4, _arg_2, 0, _local_5));
            }
            catch(e:Error)
            {
            };
            MoveInput.synth = false;
            firing = false;
        }


        private function onToggle(_arg_1:MouseEvent):void
        {
            applyOn((!(_on)));
            var _local_2:Object = prefs();
            if (((_local_2 == null) || (gameKey == null)))
            {
                return;
            };
            if (_on)
            {
                _local_2[gameKey] = true;
            }
            else
            {
                delete _local_2[gameKey];
            };
            try
            {
                game.litePreference.flush();
            }
            catch(err:Error)
            {
            };
        }

        private function keyBtn(_arg_1:String, _arg_2:uint, _arg_3:int, _arg_4:int, _arg_5:int):VolumeButton
        {
            var _local_6:VolumeButton = new VolumeButton(_arg_3, _arg_4, _arg_1, _arg_5);
            _local_6.name = String(_arg_2);
            _local_6.addEventListener(MouseEvent.MOUSE_DOWN, this.onBtnDown, false, 0, true);
            if (Multitouch.supportsTouchEvents)
            {
                _local_6.addEventListener(TouchEvent.TOUCH_BEGIN, this.onBtnTouch, false, 0, true);
            };
            this.pad.addChild(_local_6);
            return (_local_6);
        }

        private function onBtnDown(_arg_1:MouseEvent):void
        {
            if (stage == null)
            {
                return;
            };
            this.endMouse();
            this.pressed = uint(VolumeButton(_arg_1.currentTarget).name);
            this.bst = stage;
            this.bst.addEventListener(MouseEvent.MOUSE_UP, this.onBtnUp, false, 0, true);
            setKey(this.pressed, true);
        }

        private function onBtnUp(_arg_1:MouseEvent):void
        {
            this.endMouse();
        }

        private function onBtnTouch(_arg_1:TouchEvent):void
        {
            if (((_arg_1.isPrimaryTouchPoint) || (stage == null)))
            {
                return;
            };
            var _local_2:uint = uint(VolumeButton(_arg_1.currentTarget).name);
            this.touches[_arg_1.touchPointID] = _local_2;
            if (this.tst == null)
            {
                this.tst = stage;
                this.tst.addEventListener(TouchEvent.TOUCH_END, this.onTouchEnd, false, 0, true);
            };
            setKey(_local_2, true);
        }

        private function onTouchEnd(_arg_1:TouchEvent):void
        {
            var _local_2:* = this.touches[_arg_1.touchPointID];
            if (_local_2 == null)
            {
                return;
            };
            delete this.touches[_arg_1.touchPointID];
            setKey(uint(_local_2), false);
        }

        private function endBtn():void
        {
            var _local_1:String;
            for (_local_1 in this.touches)
            {
                setKey(uint(this.touches[_local_1]), false);
            };
            this.touches = {};
            if (this.tst != null)
            {
                this.tst.removeEventListener(TouchEvent.TOUCH_END, this.onTouchEnd);
                this.tst = null;
            };
            this.endMouse();
        }

        private function endMouse():void
        {
            var _local_1:uint;
            if (this.bst != null)
            {
                this.bst.removeEventListener(MouseEvent.MOUSE_UP, this.onBtnUp);
                this.bst = null;
            };
            if (this.pressed != 0)
            {
                _local_1 = this.pressed;
                this.pressed = 0;
                setKey(_local_1, false);
            };
        }


    }
}//package liteAssets.mobile

