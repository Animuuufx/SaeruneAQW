// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.mobile.MoveInput

package liteAssets.mobile
{
    import flash.display.MovieClip;
    import flash.display.Stage;
    import flash.display.DisplayObjectContainer;
    import __AS3__.vec.Vector;
    import flash.geom.Point;
    import flash.text.TextField;
    import flash.events.FocusEvent;
    import flash.display.DisplayObject;
    import flash.events.KeyboardEvent;
    import flash.events.Event;
    import flash.display.SimpleButton;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import liteAssets.mobile.*;
    import flash.text.*;
    import __AS3__.vec.*;
    import flash.utils.*;

    public class MoveInput 
    {

        private static const SYNC_MS:int = 350;
        private static const LOOK:Number = 0.6;
        private static const FINAL_MS:int = 1600;
        private static const RING:int = 120;
        private static const GRACE_MS:int = 3000;
        private static const DASH_PX:int = 180;
        private static const DASH_KEEP:Number = 0.82;
        private static var game:MovieClip;
        private static var stage:Stage;
        private static var down:Object = {};
        private static var stickX:Number = 0;
        private static var stickY:Number = 0;
        public static var synth:Boolean = false;
        private static var padX:Number = 0;
        private static var padY:Number = 0;
        private static var runOn:Boolean = false;
        private static var runX:Number = 0;
        private static var runY:Number = 0;
        private static var wantX:Number = 0;
        private static var wantY:Number = 0;
        private static var fresh:Boolean = false;
        private static var dashing:Boolean = false;
        private static var dashX:Number = 0;
        private static var dashY:Number = 0;
        private static var running:Boolean = false;
        private static var steered:Boolean = false;
        private static var lastSend:int = 0;
        private static var settling:Boolean = false;
        private static var settleAt:int = 0;
        private static var lostAt:int = 0;
        private static var sentX:int = int.MIN_VALUE;//-2147483648
        private static var sentY:int = int.MIN_VALUE;//-2147483648
        private static var finalOn:Boolean = false;
        private static var finalX:int = 0;
        private static var finalY:int = 0;
        private static var finalTS:int = 0;
        private static var mapName:String;
        private static var mapAvatar:Object;
        private static var areaMap:DisplayObjectContainer;
        private static var areaFrame:int = -1;
        private static var areas:Array = [];
        private static var ringT:Vector.<int> = new Vector.<int>(RING, true);
        private static var ringX:Vector.<Number> = new Vector.<Number>(RING, true);
        private static var ringY:Vector.<Number> = new Vector.<Number>(RING, true);
        private static var ringS:Vector.<Boolean> = new Vector.<Boolean>(RING, true);
        private static var ringN:int = 0;
        private static var ptTo:Point = new Point();
        private static var ptFrom:Point = new Point();


        public static function init(_arg_1:MovieClip):void
        {
            if (((_arg_1 == null) || (_arg_1.stage == null)))
            {
                return;
            };
            if (stage != null)
            {
                stage.removeEventListener(KeyboardEvent.KEY_DOWN, onKeyDown);
                stage.removeEventListener(KeyboardEvent.KEY_UP, onKeyUp);
                stage.removeEventListener(Event.DEACTIVATE, onDeactivate);
                stage.removeEventListener(FocusEvent.FOCUS_IN, onFocusIn, true);
            };
            game = _arg_1;
            stage = _arg_1.stage;
            stage.addEventListener(KeyboardEvent.KEY_DOWN, onKeyDown, false, 0, true);
            stage.addEventListener(KeyboardEvent.KEY_UP, onKeyUp, false, 0, true);
            stage.addEventListener(Event.DEACTIVATE, onDeactivate, false, 0, true);
            stage.addEventListener(FocusEvent.FOCUS_IN, onFocusIn, true, 0, true);
        }

        private static function onFocusIn(_arg_1:FocusEvent):void
        {
            if (!Mobile.active)
            {
                return;
            };
            var _local_2:TextField = (_arg_1.target as TextField);
            if (((!(_local_2 == null)) && (_local_2.type == TextFieldType.INPUT)))
            {
                stopAll();
            };
        }

        public static function stopAll():void
        {
            var _local_1:Object;
            var _local_2:Object;
            down = {};
            stickX = 0;
            stickY = 0;
            padX = 0;
            padY = 0;
            runOn = false;
            runX = 0;
            runY = 0;
            recompute();
            try
            {
                _local_1 = ((game != null) ? game.world : null);
                _local_2 = (((!(_local_1 == null)) && (!(_local_1.myAvatar == null))) ? _local_1.myAvatar.pMC : null);
                if (_local_2 == null)
                {
                    return;
                };
                if (_local_2.steering)
                {
                    _local_2.steerStop();
                };
                if (_local_2.walking)
                {
                    _local_2.stopWalking();
                    _local_1.steerSend(int(_local_2.x), int(_local_2.y));
                };
            }
            catch(err:Error)
            {
            };
        }

        public static function dashReady(_arg_1:Object=null):Boolean
        {
            var _local_2:Object;
            try
            {
                if (_arg_1 == null)
                {
                    _arg_1 = game.world;
                };
                _local_2 = _arg_1.uoTree[_arg_1.myAvatar.pnm];
                if (!_local_2.sta.$dsh)
                {
                    _local_2.sta.$dsh = 100;
                };
                return (_arg_1.myAvatar.dataLeaf.intSP >= _local_2.sta.$dsh);
            }
            catch(e:Error)
            {
            };
            return (false);
        }

        public static function requestDash():Boolean
        {
            var w:Object = ((game != null) ? game.world : null);
            var p:Object = (((!(w == null)) && (!(w.myAvatar == null))) ? w.myAvatar.pMC : null);
            if ((((p == null) || (!(canMove(w)))) || (!(dashReady(w)))))
            {
                return (false);
            };
            var dx:Number = wantX;
            var dy:Number = wantY;
            if (((dx == 0) && (dy == 0)))
            {
                try
                {
                    dx = ((p.mcChar.scaleX < 0) ? -1 : 1);
                }
                catch(e:Error)
                {
                    dx = 1;
                };
            };
            return (lunge(w, p, dx, dy, ((!(wantX == 0)) || (!(wantY == 0)))));
        }

        private static function lunge(_arg_1:Object, _arg_2:Object, _arg_3:Number, _arg_4:Number, _arg_5:Boolean):Boolean
        {
            var _local_9:Point;
            var _local_16:Point;
            var _local_17:Number;
            var _local_18:Number;
            var _local_19:Point;
            var _local_20:Number;
            var _local_21:Number;
            var _local_22:Boolean;
            var _local_6:Number = Math.sqrt(((_arg_3 * _arg_3) + (_arg_4 * _arg_4)));
            var _local_7:DisplayObject = (_arg_1.CHARS as DisplayObject);
            dashing = false;
            if (((_local_6 == 0) || (_local_7 == null)))
            {
                game.pDash = false;
                return (false);
            };
            _arg_3 = (_arg_3 / _local_6);
            _arg_4 = (_arg_4 / _local_6);
            var _local_8:Point = _local_7.localToGlobal(new Point(_arg_2.x, _arg_2.y));
            var _local_10:Number = DASH_PX;
            if (_arg_5)
            {
                _local_16 = _local_7.localToGlobal(new Point((_arg_2.x + (_arg_3 * 100)), (_arg_2.y + (_arg_4 * 100)))).subtract(_local_8);
                _local_17 = _local_16.length;
                _local_18 = Number.MAX_VALUE;
                if (_local_17 > 0)
                {
                    _local_16.x = (_local_16.x / _local_17);
                    _local_16.y = (_local_16.y / _local_17);
                    if (_local_16.x > 0.001)
                    {
                        _local_18 = Math.min(_local_18, ((959 - _local_8.x) / _local_16.x));
                    }
                    else
                    {
                        if (_local_16.x < -0.001)
                        {
                            _local_18 = Math.min(_local_18, ((1 - _local_8.x) / _local_16.x));
                        };
                    };
                    if (_local_16.y > 0.001)
                    {
                        _local_18 = Math.min(_local_18, ((499 - _local_8.y) / _local_16.y));
                    }
                    else
                    {
                        if (_local_16.y < -0.001)
                        {
                            _local_18 = Math.min(_local_18, ((1 - _local_8.y) / _local_16.y));
                        };
                    };
                };
                if (((_local_18 < 2) || (_local_18 == Number.MAX_VALUE)))
                {
                    game.pDash = false;
                    return (false);
                };
                _local_19 = _local_7.globalToLocal(new Point((_local_8.x + (_local_16.x * _local_18)), (_local_8.y + (_local_16.y * _local_18))));
                _local_10 = Math.sqrt((((_local_19.x - _arg_2.x) * (_local_19.x - _arg_2.x)) + ((_local_19.y - _arg_2.y) * (_local_19.y - _arg_2.y))));
            };
            var _local_11:Number = _arg_2.x;
            var _local_12:Number = _arg_2.y;
            var _local_13:Number = 12;
            while (_local_13 <= _local_10)
            {
                _local_20 = (_arg_2.x + (_arg_3 * _local_13));
                _local_21 = (_arg_2.y + (_arg_4 * _local_13));
                if (!walkable(_local_20, _local_21, _local_11, _local_12)) break;
                _local_11 = _local_20;
                _local_12 = _local_21;
                _local_13 = (_local_13 + 12);
            };
            if ((((_local_11 - _arg_2.x) * (_local_11 - _arg_2.x)) + ((_local_12 - _arg_2.y) * (_local_12 - _arg_2.y))) < 576)
            {
                game.pDash = false;
                return (false);
            };
            var _local_14:Object;
            try
            {
                _local_22 = _arg_2.mcChar.onMove;
                _local_14 = _arg_2.simulateTo(Math.round(_local_11), Math.round(_local_12), (int(_arg_1.WALKSPEED) * 3));
                _arg_2.mcChar.onMove = _local_22;
            }
            catch(e1:Error)
            {
            };
            if (((_local_14 == null) || ((((_local_14.x - _arg_2.x) * (_local_14.x - _arg_2.x)) + ((_local_14.y - _arg_2.y) * (_local_14.y - _arg_2.y))) < 576)))
            {
                game.pDash = false;
                return (false);
            };
            _local_9 = _local_7.localToGlobal(new Point(_local_11, _local_12));
            if (_arg_2.steering)
            {
                _arg_2.steerStop();
            };
            steered = false;
            fresh = false;
            var _local_15:Boolean;
            game.pDash = true;
            try
            {
                _arg_1.mvTimerHandler(null);
                _arg_1.mvTimerKill();
                _local_15 = _arg_1.walkToPoint(Math.max(1, Math.min(959, _local_9.x)), Math.max(1, Math.min(499, _local_9.y)), true);
            }
            catch(e:Error)
            {
            };
            game.pDash = false;
            dashing = ((_local_15) && (_arg_5));
            dashX = _arg_3;
            dashY = _arg_4;
            return (_local_15);
        }

        public static function setStick(_arg_1:Number, _arg_2:Number):void
        {
            if (((_arg_1 == stickX) && (_arg_2 == stickY)))
            {
                return;
            };
            stickX = _arg_1;
            stickY = _arg_2;
            if (GameKeys.active)
            {
                GameKeys.steer((stickX + padX), (stickY + padY));
            }
            else
            {
                recompute();
            };
        }

        public static function setPad(_arg_1:Number, _arg_2:Number):void
        {
            if (((_arg_1 == padX) && (_arg_2 == padY)))
            {
                return;
            };
            padX = _arg_1;
            padY = _arg_2;
            if (GameKeys.active)
            {
                GameKeys.steer((stickX + padX), (stickY + padY));
            }
            else
            {
                recompute();
            };
        }

        public static function setRun(_arg_1:Boolean, _arg_2:Number=0, _arg_3:Number=0):void
        {
            var _local_4:Number = ((_arg_1) ? _arg_2 : 0);
            var _local_5:Number = ((_arg_1) ? _arg_3 : 0);
            if ((((_arg_1 == runOn) && (_local_4 == runX)) && (_local_5 == runY)))
            {
                return;
            };
            runOn = _arg_1;
            runX = _local_4;
            runY = _local_5;
            recompute();
        }

        public static function get samples():Array
        {
            var _local_4:int;
            var _local_1:Array = [];
            var _local_2:int = Math.min(ringN, RING);
            var _local_3:int = (ringN - _local_2);
            while (_local_3 < ringN)
            {
                _local_4 = (_local_3 % RING);
                _local_1.push(((((((ringT[_local_4] + ",") + (Math.round((ringX[_local_4] * 10)) / 10)) + ",") + (Math.round((ringY[_local_4] * 10)) / 10)) + ",") + ((ringS[_local_4]) ? 1 : 0)));
                _local_3++;
            };
            return (_local_1);
        }

        public static function smoothness():String
        {
            var _local_10:int;
            var _local_11:int;
            var _local_12:int;
            var _local_13:Number;
            var _local_14:Number;
            var _local_15:Number;
            var _local_1:int = Math.min(ringN, RING);
            var _local_2:int;
            var _local_3:int;
            var _local_4:int;
            var _local_5:Number = 0;
            var _local_6:Number = 0;
            var _local_7:int = ((ringN - _local_1) + 1);
            while (_local_7 < ringN)
            {
                _local_10 = ((_local_7 - 1) % RING);
                _local_11 = (_local_7 % RING);
                if (!((!(ringS[_local_10])) || (!(ringS[_local_11]))))
                {
                    _local_12 = (ringT[_local_11] - ringT[_local_10]);
                    if (_local_12 > 0)
                    {
                        _local_13 = (ringX[_local_11] - ringX[_local_10]);
                        _local_14 = (ringY[_local_11] - ringY[_local_10]);
                        _local_15 = ((Math.sqrt(((_local_13 * _local_13) + (_local_14 * _local_14))) * 1000) / _local_12);
                        _local_2++;
                        if (_local_15 < 1)
                        {
                            _local_3++;
                        };
                        if (_local_12 > _local_4)
                        {
                            _local_4 = _local_12;
                        };
                        _local_5 = (_local_5 + _local_15);
                        _local_6 = (_local_6 + (_local_15 * _local_15));
                    };
                };
                _local_7++;
            };
            if (_local_2 == 0)
            {
                return ("frames=0");
            };
            var _local_8:Number = (_local_5 / _local_2);
            var _local_9:Number = Math.sqrt(Math.max(0, ((_local_6 / _local_2) - (_local_8 * _local_8))));
            return (((((((((("frames=" + _local_2) + " stalls=") + _local_3) + " speed=") + Math.round(_local_8)) + "px/s sd=") + (Math.round((_local_9 * 10)) / 10)) + " maxDt=") + _local_4) + "ms");
        }

        public static function clearSamples():void
        {
            ringN = 0;
        }

        private static function axis(_arg_1:int):int
        {
            var _local_2:Object = (((!(game == null)) && (!(game.litePreference == null))) ? game.litePreference.data.keys : null);
            if (_local_2 != null)
            {
                if (_local_2["Move Up"] == _arg_1)
                {
                    return (1);
                };
                if (_local_2["Move Down"] == _arg_1)
                {
                    return (2);
                };
                if (_local_2["Move Left"] == _arg_1)
                {
                    return (3);
                };
                if (_local_2["Move Right"] == _arg_1)
                {
                    return (4);
                };
            };
            switch (_arg_1)
            {
                case 38:
                    return (1);
                case 40:
                    return (2);
                case 37:
                    return (3);
                case 39:
                    return (4);
            };
            return (0);
        }

        private static function isBound(_arg_1:int):Boolean
        {
            var _local_3:String;
            var _local_2:Object = (((!(game == null)) && (!(game.litePreference == null))) ? game.litePreference.data.keys : null);
            if (_local_2 == null)
            {
                return (false);
            };
            for (_local_3 in _local_2)
            {
                if (((_local_2[_local_3] == _arg_1) && (!(_local_3.indexOf("Move ") == 0))))
                {
                    return (true);
                };
            };
            return (false);
        }

        private static function onKeyDown(_arg_1:KeyboardEvent):void
        {
            var _local_2:int = axis(_arg_1.keyCode);
            if ((((synth) || (_local_2 == 0)) || (down[_arg_1.keyCode])))
            {
                return;
            };
            if (((_arg_1.ctrlKey) || (_arg_1.altKey)))
            {
                return;
            };
            if (((!(stage.focus == null)) && ("text" in stage.focus)))
            {
                return;
            };
            if (isBound(_arg_1.keyCode))
            {
                return;
            };
            down[_arg_1.keyCode] = _local_2;
            recompute();
        }

        private static function onKeyUp(_arg_1:KeyboardEvent):void
        {
            if (synth)
            {
                return;
            };
            if (!down[_arg_1.keyCode])
            {
                return;
            };
            delete down[_arg_1.keyCode];
            recompute();
        }

        private static function onDeactivate(_arg_1:Event):void
        {
            down = {};
            stickX = 0;
            stickY = 0;
            padX = 0;
            padY = 0;
            recompute();
        }

        private static function recompute():void
        {
            var _local_1:Number;
            var _local_2:Number;
            var _local_6:Boolean;
            var _local_7:Boolean;
            var _local_8:Boolean;
            var _local_9:Boolean;
            var _local_10:int;
            if (game == null)
            {
                return;
            };
            if (runOn)
            {
                _local_1 = runX;
                _local_2 = runY;
            }
            else
            {
                _local_6 = false;
                _local_7 = false;
                _local_8 = false;
                _local_9 = false;
                for each (_local_10 in down)
                {
                    if (_local_10 == 1)
                    {
                        _local_6 = true;
                    }
                    else
                    {
                        if (_local_10 == 2)
                        {
                            _local_7 = true;
                        }
                        else
                        {
                            if (_local_10 == 3)
                            {
                                _local_8 = true;
                            }
                            else
                            {
                                if (_local_10 == 4)
                                {
                                    _local_9 = true;
                                };
                            };
                        };
                    };
                };
                _local_1 = (((((_local_9) ? 1 : 0) - ((_local_8) ? 1 : 0)) + stickX) + padX);
                _local_2 = (((((_local_7) ? 1 : 0) - ((_local_6) ? 1 : 0)) + stickY) + padY);
            };
            var _local_3:Number = Math.sqrt(((_local_1 * _local_1) + (_local_2 * _local_2)));
            var _local_4:Boolean = ((!(wantX == 0)) || (!(wantY == 0)));
            if (_local_3 < 0.05)
            {
                wantX = 0;
                wantY = 0;
                fresh = false;
                if (_local_4)
                {
                    release();
                };
                return;
            };
            _local_1 = (_local_1 / _local_3);
            _local_2 = (_local_2 / _local_3);
            if (((!(_local_4)) || (((_local_1 * wantX) + (_local_2 * wantY)) < 0.995)))
            {
                fresh = true;
            };
            wantX = _local_1;
            wantY = _local_2;
            snapshotMap();
            start();
            var _local_5:Object = game.world;
            if ((((!(_local_5 == null)) && (!(_local_5.myAvatar == null))) && (!(_local_5.myAvatar.pMC == null))))
            {
                tick(_local_5, _local_5.myAvatar.pMC);
            };
        }

        private static function snapshotMap():void
        {
            var _local_1:Object = game.world;
            mapName = ((_local_1 != null) ? _local_1.strMapName : null);
            mapAvatar = (((!(_local_1 == null)) && (!(_local_1.myAvatar == null))) ? _local_1.myAvatar.pMC : null);
        }

        private static function start():void
        {
            if (((running) || (stage == null)))
            {
                return;
            };
            running = true;
            stage.addEventListener(Event.ENTER_FRAME, onFrame);
        }

        private static function halt():void
        {
            if (!running)
            {
                return;
            };
            running = false;
            stage.removeEventListener(Event.ENTER_FRAME, onFrame);
        }

        private static function drop():void
        {
            if (mapAvatar != null)
            {
                try
                {
                    if (mapAvatar.steering)
                    {
                        mapAvatar.steerStop();
                    };
                }
                catch(e:Error)
                {
                };
            };
            wantX = 0;
            wantY = 0;
            fresh = false;
            steered = false;
            dashing = false;
            finalOn = false;
            settling = false;
            lostAt = 0;
            halt();
        }

        private static function onFrame(_arg_1:Event):void
        {
            var _local_4:String;
            var _local_5:int;
            var _local_2:Object = ((game != null) ? game.world : null);
            var _local_3:Object = (((!(_local_2 == null)) && (!(_local_2.myAvatar == null))) ? _local_2.myAvatar.pMC : null);
            if (((((_local_2 == null) || (_local_3 == null)) || (!(_local_3 == mapAvatar))) || (!(_local_2.strMapName == mapName))))
            {
                if (((wantX == 0) && (wantY == 0)))
                {
                    drop();
                    return;
                };
                _local_4 = ((_local_2 != null) ? _local_2.strMapName : null);
                if (((((_local_2 == null) || (_local_3 == null)) || (_local_4 == null)) || (_local_4 == "")))
                {
                    _local_5 = getTimer();
                    if (lostAt == 0)
                    {
                        lostAt = _local_5;
                    }
                    else
                    {
                        if ((_local_5 - lostAt) > GRACE_MS)
                        {
                            drop();
                        };
                    };
                    return;
                };
                rebind(_local_2, _local_3);
            };
            lostAt = 0;
            record(_local_3);
            if (finalOn)
            {
                sendFinal(_local_2);
            };
            if (((wantX == 0) && (wantY == 0)))
            {
                if (!finalOn)
                {
                    halt();
                };
                return;
            };
            tick(_local_2, _local_3);
        }

        private static function rebind(_arg_1:Object, _arg_2:Object):void
        {
            if (((!(mapAvatar == null)) && (!(mapAvatar == _arg_2))))
            {
                try
                {
                    if (mapAvatar.steering)
                    {
                        mapAvatar.steerStop();
                    };
                }
                catch(e:Error)
                {
                };
            };
            mapAvatar = _arg_2;
            mapName = _arg_1.strMapName;
            steered = false;
            dashing = false;
            finalOn = false;
            fresh = true;
            settling = true;
            settleAt = 0;
            sentX = int.MIN_VALUE;
            sentY = int.MIN_VALUE;
        }

        private static function tick(_arg_1:Object, _arg_2:Object):void
        {
            var _local_7:int;
            if (((!(_arg_2 == mapAvatar)) || (!(_arg_1.strMapName == mapName))))
            {
                return;
            };
            if (!canMove(_arg_1))
            {
                if (_arg_2.steering)
                {
                    _arg_2.steerStop();
                    if ((((steered) && (_arg_1.bitWalk)) && (alive(_arg_1))))
                    {
                        queueFinal(_arg_1, _arg_2);
                    };
                };
                steered = false;
                if ((((dashing) && (_arg_1.bitWalk)) && (alive(_arg_1))))
                {
                    if (_arg_2.walking)
                    {
                        _arg_2.stopWalking();
                    };
                    _arg_1.mvTimerKill();
                    queueFinal(_arg_1, _arg_2);
                };
                dashing = false;
                settleAt = 0;
                return;
            };
            if (settling)
            {
                _local_7 = getTimer();
                if (settleAt == 0)
                {
                    settleAt = _local_7;
                };
                if ((_local_7 - settleAt) < SYNC_MS)
                {
                    return;
                };
                settling = false;
            };
            if (((game.pDash) && ((!(wantX == 0)) || (!(wantY == 0)))))
            {
                if (dashReady(_arg_1))
                {
                    lunge(_arg_1, _arg_2, wantX, wantY, true);
                    return;
                };
                game.pDash = false;
            };
            if (dashing)
            {
                if (((_arg_2.walking) && (((wantX * dashX) + (wantY * dashY)) >= DASH_KEEP)))
                {
                    return;
                };
                dashing = false;
                fresh = true;
                _arg_1.mvTimerKill();
            };
            if (!_arg_2.steering)
            {
                steered = false;
                if (((_arg_2.walking) && (!(fresh))))
                {
                    return;
                };
                _arg_2.steer(wantX, wantY, int(_arg_1.WALKSPEED), walkable);
                fresh = false;
                if (!_arg_2.steering)
                {
                    return;
                };
                steered = true;
                finalOn = false;
                lastSend = (getTimer() - SYNC_MS);
            }
            else
            {
                _arg_2.steer(wantX, wantY, int(_arg_1.WALKSPEED), walkable);
                fresh = false;
            };
            var _local_3:int = getTimer();
            if ((_local_3 - lastSend) < SYNC_MS)
            {
                return;
            };
            var _local_4:Point = _arg_2.steerAhead(LOOK);
            var _local_5:int = int(_local_4.x);
            var _local_6:int = int(_local_4.y);
            if (((_local_5 == sentX) && (_local_6 == sentY)))
            {
                lastSend = _local_3;
            }
            else
            {
                if (_arg_1.steerSend(_local_5, _local_6))
                {
                    sentX = _local_5;
                    sentY = _local_6;
                    lastSend = _local_3;
                };
            };
        }

        private static function release():void
        {
            var _local_1:Object = ((game != null) ? game.world : null);
            var _local_2:Object = (((!(_local_1 == null)) && (!(_local_1.myAvatar == null))) ? _local_1.myAvatar.pMC : null);
            if ((((_local_2 == null) || (!(_local_2 == mapAvatar))) || (!(_local_1.strMapName == mapName))))
            {
                drop();
                return;
            };
            if (dashing)
            {
                dashing = false;
                if (_local_2.walking)
                {
                    _local_2.stopWalking();
                    if (((_local_1.bitWalk) && (alive(_local_1))))
                    {
                        _local_1.mvTimerKill();
                        queueFinal(_local_1, _local_2);
                    };
                };
                return;
            };
            var _local_3:Boolean = steered;
            steered = false;
            if (((!(_local_3)) || (!(_local_2.steering))))
            {
                return;
            };
            _local_2.steerStop();
            if (((_local_1.bitWalk) && (alive(_local_1))))
            {
                queueFinal(_local_1, _local_2);
            };
        }

        private static function queueFinal(_arg_1:Object, _arg_2:Object):void
        {
            finalX = Math.round(_arg_2.x);
            finalY = Math.round(_arg_2.y);
            if (((finalX == sentX) && (finalY == sentY)))
            {
                return;
            };
            finalOn = true;
            finalTS = getTimer();
            sendFinal(_arg_1);
            if (finalOn)
            {
                start();
            };
        }

        private static function sendFinal(_arg_1:Object):void
        {
            if (((!(_arg_1.bitWalk)) || ((getTimer() - finalTS) > FINAL_MS)))
            {
                finalOn = false;
                return;
            };
            if (_arg_1.steerSend(finalX, finalY))
            {
                sentX = finalX;
                sentY = finalY;
                finalOn = false;
            };
        }

        private static function canMove(_arg_1:Object):Boolean
        {
            if (((!(_arg_1.bitWalk)) || (!(alive(_arg_1)))))
            {
                return (false);
            };
            try
            {
                return (!(_arg_1.auraMoveBlocked()));
            }
            catch(e:Error)
            {
            };
            return (true);
        }

        private static function alive(_arg_1:Object):Boolean
        {
            var _local_2:Object = _arg_1.myAvatar.dataLeaf;
            return (((_local_2 == null) || (!("intState" in _local_2))) || (!(_local_2.intState == 0)));
        }

        private static function walkable(_arg_1:Number, _arg_2:Number, _arg_3:Number, _arg_4:Number):Boolean
        {
            var _local_5:Object = ((game != null) ? game.world : null);
            var _local_6:DisplayObject = ((_local_5 != null) ? (_local_5.CHARS as DisplayObject) : null);
            if (_local_6 == null)
            {
                return (true);
            };
            ptTo.x = _arg_1;
            ptTo.y = _arg_2;
            ptFrom.x = _arg_3;
            ptFrom.y = _arg_4;
            var _local_7:Point = _local_6.localToGlobal(ptTo);
            var _local_8:Point = _local_6.localToGlobal(ptFrom);
            var _local_9:Number = outside(_local_7);
            if (((_local_9 > 0) && (_local_9 >= outside(_local_8))))
            {
                return (false);
            };
            refreshAreas((_local_5.map as DisplayObjectContainer));
            if (((areas.length == 0) || (inArea(_local_7))))
            {
                return (true);
            };
            return (!(inArea(_local_8)));
        }

        private static function outside(_arg_1:Point):Number
        {
            return (Math.max(0, -(_arg_1.x), (_arg_1.x - 960)) + Math.max(0, -(_arg_1.y), (_arg_1.y - 500)));
        }

        private static function refreshAreas(_arg_1:DisplayObjectContainer):void
        {
            var _local_4:MovieClip;
            var _local_2:int = ((_arg_1 is MovieClip) ? MovieClip(_arg_1).currentFrame : 0);
            if (((_arg_1 == areaMap) && (_local_2 == areaFrame)))
            {
                return;
            };
            areaMap = _arg_1;
            areaFrame = _local_2;
            areas = [];
            if (_arg_1 == null)
            {
                return;
            };
            var _local_3:int;
            while (_local_3 < _arg_1.numChildren)
            {
                _local_4 = (_arg_1.getChildAt(_local_3) as MovieClip);
                if (_local_4 != null)
                {
                    try
                    {
                        if ((("walk" in _local_4) && (_local_4.btnWalkingArea is DisplayObject)))
                        {
                            areas.push(_local_4.btnWalkingArea);
                        };
                    }
                    catch(e:Error)
                    {
                    };
                };
                _local_3++;
            };
        }

        private static function inArea(_arg_1:Point):Boolean
        {
            var _local_3:DisplayObject;
            var _local_4:SimpleButton;
            var _local_5:DisplayObject;
            var _local_6:Point;
            var _local_2:int;
            while (_local_2 < areas.length)
            {
                _local_3 = areas[_local_2];
                if (!(((_local_3 == null) || (_local_3.stage == null)) || (!(_local_3.parent.visible))))
                {
                    _local_4 = (_local_3 as SimpleButton);
                    _local_5 = (((!(_local_4 == null)) && (!(_local_4.hitTestState == null))) ? _local_4.hitTestState : _local_3);
                    if (((_local_5 == _local_3) || (!(_local_5.stage == null))))
                    {
                        if (_local_5.hitTestPoint(_arg_1.x, _arg_1.y, true))
                        {
                            return (true);
                        };
                    }
                    else
                    {
                        _local_6 = _local_3.globalToLocal(_arg_1);
                        if (_local_5.hitTestPoint(_local_6.x, _local_6.y, true))
                        {
                            return (true);
                        };
                    };
                };
                _local_2++;
            };
            return (false);
        }

        private static function record(_arg_1:Object):void
        {
            var _local_2:int = (ringN % RING);
            ringT[_local_2] = getTimer();
            ringX[_local_2] = _arg_1.x;
            ringY[_local_2] = _arg_1.y;
            ringS[_local_2] = (_arg_1.steering == true);
            ringN++;
        }


    }
}//package liteAssets.mobile

