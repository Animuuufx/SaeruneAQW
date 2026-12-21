// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.mobile.GamePad

package liteAssets.mobile
{
    import __AS3__.vec.Vector;
    import flash.display.MovieClip;
    import flash.display.Stage;
    import flash.ui.GameInput;
    import flash.ui.GameInputDevice;
    import flash.ui.GameInputControl;
    import flash.events.GameInputEvent;
    import flash.events.Event;
    import flash.events.*;
    import flash.system.*;
    import flash.ui.*;
    import __AS3__.vec.*;

    public class GamePad 
    {

        public static const ACTIONS:Vector.<String> = Vector.<String>(["Auto Attack", "Skill 1", "Skill 2", "Skill 3", "Skill 4", "Skill 5", "Target Random Monster", "Cancel Target", "Options", "Inventory", "Dash"]);
        private static const DEAD:Number = 0.22;
        private static const PRESS:Number = 0.5;
        private static const NB:int = 11;
        private static const SX:int = 0;
        private static const SY:int = 1;
        private static const DU:int = 2;
        private static const DD:int = 3;
        private static const DL:int = 4;
        private static const DR:int = 5;
        private static const HX:int = 6;
        private static const HY:int = 7;
        private static const MOVE_N:int = 8;
        private static const MOVE_A:Vector.<String> = Vector.<String>(["AXIS_0", "AXIS_1", "BUTTON_19", "BUTTON_20", "BUTTON_21", "BUTTON_22", "AXIS_15", "AXIS_16"]);
        private static const MOVE_D:Vector.<String> = Vector.<String>(["AXIS_0", "AXIS_1", "BUTTON_16", "BUTTON_17", "BUTTON_18", "BUTTON_19", null, null]);
        private static const DEF_A:Vector.<String> = Vector.<String>(["BUTTON_96", "BUTTON_99", "BUTTON_100", "BUTTON_97", "BUTTON_103", "BUTTON_102", "BUTTON_105", "BUTTON_104", "BUTTON_108", "BUTTON_109", "BUTTON_106"]);
        private static const DEF_D:Vector.<String> = Vector.<String>(["BUTTON_4", "BUTTON_6", "BUTTON_7", "BUTTON_5", "BUTTON_9", "BUTTON_8", "BUTTON_11", "BUTTON_10", "BUTTON_13", "BUTTON_12", "BUTTON_14"]);
        private static const UNALIAS_A:Object = {
            "AXIS_17":"BUTTON_104",
            "AXIS_18":"BUTTON_105"
        };
        private static const NAMES_A:Object = {
            "BUTTON_96":"A",
            "BUTTON_97":"B",
            "BUTTON_99":"X",
            "BUTTON_100":"Y",
            "BUTTON_102":"LB",
            "BUTTON_103":"RB",
            "BUTTON_104":"LT",
            "BUTTON_105":"RT",
            "BUTTON_106":"L3",
            "BUTTON_107":"R3",
            "BUTTON_108":"Start",
            "BUTTON_109":"Back"
        };
        private static const NAMES_D:Object = {
            "BUTTON_4":"A",
            "BUTTON_5":"B",
            "BUTTON_6":"X",
            "BUTTON_7":"Y",
            "BUTTON_8":"LB",
            "BUTTON_9":"RB",
            "BUTTON_10":"LT",
            "BUTTON_11":"RT",
            "BUTTON_12":"Back",
            "BUTTON_13":"Start",
            "BUTTON_14":"L3",
            "BUTTON_15":"R3"
        };
        private static var game:MovieClip;
        private static var stage:Stage;
        private static var input:GameInput;
        private static var devices:Vector.<GameInputDevice> = new Vector.<GameInputDevice>();
        private static var moves:Vector.<Vector.<GameInputControl>> = new Vector.<Vector.<GameInputControl>>();
        private static var acts:Vector.<Array> = new Vector.<Array>();
        private static var android:Boolean = false;
        private static var polling:Boolean = false;
        private static var held:Vector.<Boolean> = new Vector.<Boolean>(NB, true);
        private static var down:Vector.<Boolean> = new Vector.<Boolean>(NB, true);
        private static var codes:Vector.<int> = new Vector.<int>(NB, true);
        private static var binds:Vector.<String>;
        private static var onCapture:Function;
        private static var baseline:Object;
        public static var suspended:Boolean = false;


        public static function init(_arg_1:MovieClip):void
        {
            if ((((_arg_1 == null) || (_arg_1.stage == null)) || (!(GameInput.isSupported))))
            {
                return;
            };
            stop();
            game = _arg_1;
            stage = _arg_1.stage;
            android = (((Capabilities.manufacturer + " ") + Capabilities.version).indexOf("Android") >= 0);
            loadBinds();
            if (input == null)
            {
                input = new GameInput();
                input.addEventListener(GameInputEvent.DEVICE_ADDED, onAdded);
                input.addEventListener(GameInputEvent.DEVICE_REMOVED, onRemoved);
                input.addEventListener(GameInputEvent.DEVICE_UNUSABLE, onRemoved);
            };
            var _local_2:int;
            while (_local_2 < GameInput.numDevices)
            {
                add(GameInput.getDeviceAt(_local_2));
                _local_2++;
            };
        }

        public static function stop():void
        {
            cancelCapture();
            devices.length = 0;
            moves.length = 0;
            acts.length = 0;
            idle();
        }

        public static function get disabled():Boolean
        {
            try
            {
                return ((!(game == null)) && (game.litePreference.data.dOptions["bPadOff"] == true));
            }
            catch(e:Error)
            {
            };
            return (false);
        }

        public static function setDisabled(_arg_1:Boolean):void
        {
            var _local_2:GameInputDevice;
            var _local_3:int;
            if (game == null)
            {
                return;
            };
            try
            {
                if (game.litePreference.data.dOptions == null)
                {
                    game.litePreference.data.dOptions = {};
                };
                game.litePreference.data.dOptions["bPadOff"] = _arg_1;
                game.litePreference.flush();
            }
            catch(e:Error)
            {
            };
            if (_arg_1)
            {
                for each (_local_2 in devices)
                {
                    try
                    {
                        _local_2.enabled = false;
                    }
                    catch(e2:Error)
                    {
                    };
                };
                stop();
            }
            else
            {
                _local_3 = 0;
                while (_local_3 < GameInput.numDevices)
                {
                    add(GameInput.getDeviceAt(_local_3));
                    _local_3++;
                };
            };
        }

        public static function get connectedName():String
        {
            return ((devices.length > 0) ? devices[0].name : null);
        }

        public static function bindOf(_arg_1:int):String
        {
            if (binds == null)
            {
                loadBinds();
            };
            return (binds[_arg_1]);
        }

        public static function label(_arg_1:String):String
        {
            if (_arg_1 == null)
            {
                return ("None");
            };
            var _local_2:Object = ((android) ? NAMES_A : NAMES_D);
            if (_local_2[_arg_1] != null)
            {
                return (_local_2[_arg_1]);
            };
            if (_arg_1.indexOf("BUTTON_") == 0)
            {
                return ("Button " + _arg_1.substr(7));
            };
            return (_arg_1);
        }

        public static function setBind(_arg_1:int, _arg_2:String):void
        {
            if (binds == null)
            {
                loadBinds();
            };
            var _local_3:String = binds[_arg_1];
            var _local_4:int;
            while (_local_4 < NB)
            {
                if (((!(_local_4 == _arg_1)) && (binds[_local_4] == _arg_2)))
                {
                    binds[_local_4] = _local_3;
                };
                _local_4++;
            };
            binds[_arg_1] = _arg_2;
            saveBinds();
            remap();
        }

        public static function resetBinds():void
        {
            binds = ((android) ? DEF_A : DEF_D).concat();
            saveBinds();
            remap();
        }

        public static function capture(_arg_1:Function):void
        {
            onCapture = _arg_1;
            baseline = null;
        }

        public static function cancelCapture():void
        {
            onCapture = null;
            baseline = null;
        }

        private static function prefKey():String
        {
            return ((android) ? "padBindsA" : "padBindsD");
        }

        private static function loadBinds():void
        {
            var _local_1:Object;
            var _local_2:Vector.<Boolean>;
            var _local_3:int;
            var _local_4:*;
            var _local_5:int;
            binds = ((android) ? DEF_A : DEF_D).concat();
            try
            {
                _local_1 = game.litePreference.data.dOptions[prefKey()];
                if (_local_1 == null)
                {
                    return;
                };
                _local_2 = new Vector.<Boolean>(NB, true);
                _local_3 = 0;
                while (_local_3 < NB)
                {
                    _local_4 = _local_1[ACTIONS[_local_3]];
                    if (((_local_4 is String) && (String(_local_4).length > 0)))
                    {
                        binds[_local_3] = String(_local_4);
                        _local_2[_local_3] = true;
                    };
                    _local_3++;
                };
                _local_3 = 0;
                while (_local_3 < NB)
                {
                    if (!((_local_2[_local_3]) || (binds[_local_3] == null)))
                    {
                        _local_5 = 0;
                        while (_local_5 < NB)
                        {
                            if ((((!(_local_5 == _local_3)) && (_local_2[_local_5])) && (binds[_local_5] == binds[_local_3])))
                            {
                                binds[_local_3] = null;
                                break;
                            };
                            _local_5++;
                        };
                    };
                    _local_3++;
                };
            }
            catch(e:Error)
            {
            };
        }

        private static function saveBinds():void
        {
            var _local_1:Object;
            var _local_2:int;
            try
            {
                _local_1 = {};
                _local_2 = 0;
                while (_local_2 < NB)
                {
                    _local_1[ACTIONS[_local_2]] = binds[_local_2];
                    _local_2++;
                };
                if (game.litePreference.data.dOptions == null)
                {
                    game.litePreference.data.dOptions = {};
                };
                game.litePreference.data.dOptions[prefKey()] = _local_1;
                game.litePreference.flush();
            }
            catch(e:Error)
            {
            };
        }

        private static function idle():void
        {
            if (stage != null)
            {
                stage.removeEventListener(Event.ENTER_FRAME, onFrame);
            };
            polling = false;
            var _local_1:int;
            while (_local_1 < NB)
            {
                down[_local_1] = false;
                _local_1++;
            };
            sync();
            MoveInput.setPad(0, 0);
        }

        private static function onAdded(_arg_1:GameInputEvent):void
        {
            add(_arg_1.device);
        }

        private static function onRemoved(_arg_1:GameInputEvent):void
        {
            var _local_2:int = devices.indexOf(_arg_1.device);
            if (_local_2 < 0)
            {
                return;
            };
            devices.splice(_local_2, 1);
            moves.splice(_local_2, 1);
            acts.splice(_local_2, 1);
            notify("Controller disconnected");
            if (devices.length == 0)
            {
                idle();
            };
        }

        private static function add(_arg_1:GameInputDevice):void
        {
            if (((((_arg_1 == null) || (stage == null)) || (devices.indexOf(_arg_1) >= 0)) || (disabled)))
            {
                return;
            };
            _arg_1.enabled = true;
            devices.push(_arg_1);
            moves.push(moveList(_arg_1));
            acts.push(actList(_arg_1));
            notify(("Controller connected: " + _arg_1.name));
            if (!polling)
            {
                polling = true;
                stage.addEventListener(Event.ENTER_FRAME, onFrame);
            };
        }

        private static function remap():void
        {
            var _local_1:int;
            while (_local_1 < devices.length)
            {
                acts[_local_1] = actList(devices[_local_1]);
                _local_1++;
            };
        }

        private static function moveList(_arg_1:GameInputDevice):Vector.<GameInputControl>
        {
            var _local_5:GameInputControl;
            var _local_6:int;
            var _local_2:Vector.<String> = ((android) ? MOVE_A : MOVE_D);
            var _local_3:Vector.<GameInputControl> = new Vector.<GameInputControl>(MOVE_N, true);
            var _local_4:int;
            while (_local_4 < _arg_1.numControls)
            {
                _local_5 = _arg_1.getControlAt(_local_4);
                _local_6 = _local_2.indexOf(_local_5.id);
                if (_local_6 >= 0)
                {
                    _local_3[_local_6] = _local_5;
                };
                _local_4++;
            };
            return (_local_3);
        }

        private static function actList(_arg_1:GameInputDevice):Array
        {
            var _local_5:GameInputControl;
            var _local_6:String;
            if (binds == null)
            {
                loadBinds();
            };
            var _local_2:Array = [];
            var _local_3:int;
            while (_local_3 < NB)
            {
                _local_2.push([]);
                _local_3++;
            };
            var _local_4:int;
            while (_local_4 < _arg_1.numControls)
            {
                _local_5 = _arg_1.getControlAt(_local_4);
                _local_6 = (((android) && (!(UNALIAS_A[_local_5.id] == null))) ? UNALIAS_A[_local_5.id] : _local_5.id);
                _local_3 = 0;
                while (_local_3 < NB)
                {
                    if (binds[_local_3] == _local_6)
                    {
                        _local_2[_local_3].push(_local_5);
                    };
                    _local_3++;
                };
                _local_4++;
            };
            return (_local_2);
        }

        private static function bindable(_arg_1:GameInputControl):String
        {
            var _local_2:String = _arg_1.id;
            if (((android) && (!(UNALIAS_A[_local_2] == null))))
            {
                return (UNALIAS_A[_local_2]);
            };
            if (_local_2.indexOf("BUTTON_") != 0)
            {
                return (null);
            };
            if (((android) ? MOVE_A : MOVE_D).indexOf(_local_2) >= 0)
            {
                return (null);
            };
            return (_local_2);
        }

        private static function captureFrame():void
        {
            var _local_5:String;
            var _local_7:GameInputDevice;
            var _local_8:int;
            var _local_9:GameInputControl;
            var _local_10:String;
            var _local_1:Object = {};
            var _local_2:String;
            var _local_3:int;
            while (_local_3 < devices.length)
            {
                _local_7 = devices[_local_3];
                _local_8 = 0;
                while (_local_8 < _local_7.numControls)
                {
                    _local_9 = _local_7.getControlAt(_local_8);
                    if (_local_9.value >= PRESS)
                    {
                        _local_10 = bindable(_local_9);
                        if (_local_10 != null)
                        {
                            _local_1[_local_10] = true;
                            if ((((!(baseline == null)) && (!(baseline[_local_10] == true))) && (_local_2 == null)))
                            {
                                _local_2 = _local_10;
                            };
                        };
                    };
                    _local_8++;
                };
                _local_3++;
            };
            if (baseline == null)
            {
                baseline = _local_1;
                return;
            };
            var _local_4:Array = [];
            for (_local_5 in baseline)
            {
                if (_local_1[_local_5] != true)
                {
                    _local_4.push(_local_5);
                };
            };
            for each (_local_5 in _local_4)
            {
                delete baseline[_local_5];
            };
            if (_local_2 == null)
            {
                return;
            };
            var _local_6:Function = onCapture;
            cancelCapture();
            if (_local_6 != null)
            {
                (_local_6(_local_2));
            };
        }

        private static function notify(_arg_1:String):void
        {
            trace(_arg_1);
            try
            {
                game.chatF.pushMsg("server", _arg_1, "SERVER", "", 0);
            }
            catch(e:Error)
            {
            };
        }

        private static function onFrame(_arg_1:Event):void
        {
            var _local_2:int;
            var _local_10:Vector.<GameInputControl>;
            var _local_11:Array;
            var _local_12:GameInputControl;
            var _local_13:Number;
            var _local_14:int;
            var _local_15:int;
            if (((!(onCapture == null)) || (suspended)))
            {
                if (onCapture != null)
                {
                    captureFrame();
                };
                _local_2 = 0;
                while (_local_2 < NB)
                {
                    down[_local_2] = false;
                    _local_2++;
                };
                MoveInput.setPad(0, 0);
                sync();
                return;
            };
            var _local_3:Boolean = ((!(stage.focus == null)) && ("text" in stage.focus));
            var _local_4:Number = 0;
            var _local_5:Number = 0;
            var _local_6:Number = 0;
            var _local_7:Number = 0;
            _local_2 = 0;
            while (_local_2 < NB)
            {
                down[_local_2] = false;
                _local_2++;
            };
            var _local_8:int;
            while (_local_8 < moves.length)
            {
                _local_10 = moves[_local_8];
                if (_local_10[SX] != null)
                {
                    _local_4 = (_local_4 + _local_10[SX].value);
                };
                if (_local_10[SY] != null)
                {
                    _local_5 = (_local_5 + _local_10[SY].value);
                };
                if (_local_10[HX] != null)
                {
                    _local_6 = (_local_6 + _local_10[HX].value);
                };
                if (_local_10[HY] != null)
                {
                    _local_7 = (_local_7 + _local_10[HY].value);
                };
                if (((!(_local_10[DU] == null)) && (_local_10[DU].value >= PRESS)))
                {
                    _local_7--;
                };
                if (((!(_local_10[DD] == null)) && (_local_10[DD].value >= PRESS)))
                {
                    _local_7 = (_local_7 + 1);
                };
                if (((!(_local_10[DL] == null)) && (_local_10[DL].value >= PRESS)))
                {
                    _local_6--;
                };
                if (((!(_local_10[DR] == null)) && (_local_10[DR].value >= PRESS)))
                {
                    _local_6 = (_local_6 + 1);
                };
                _local_11 = acts[_local_8];
                _local_2 = 0;
                while (_local_2 < NB)
                {
                    for each (_local_12 in _local_11[_local_2])
                    {
                        if (_local_12.value >= PRESS)
                        {
                            down[_local_2] = true;
                        };
                    };
                    _local_2++;
                };
                _local_8++;
            };
            if (_local_3)
            {
                _local_2 = 0;
                while (_local_2 < NB)
                {
                    down[_local_2] = false;
                    _local_2++;
                };
                MoveInput.setPad(0, 0);
                sync();
                return;
            };
            var _local_9:Number = Math.sqrt(((_local_4 * _local_4) + (_local_5 * _local_5)));
            if (_local_9 > 1)
            {
                _local_4 = (_local_4 / _local_9);
                _local_5 = (_local_5 / _local_9);
                _local_9 = 1;
            };
            if (_local_9 > DEAD)
            {
                _local_13 = (((_local_9 - DEAD) / (1 - DEAD)) / _local_9);
                MoveInput.setPad((_local_4 * _local_13), (_local_5 * _local_13));
            }
            else
            {
                _local_14 = ((_local_6 > PRESS) ? 1 : ((_local_6 < -(PRESS)) ? -1 : 0));
                _local_15 = ((_local_7 > PRESS) ? 1 : ((_local_7 < -(PRESS)) ? -1 : 0));
                if (((!(_local_14 == 0)) && (!(_local_15 == 0))))
                {
                    MoveInput.setPad((_local_14 * 0.70710678), (_local_15 * 0.70710678));
                }
                else
                {
                    MoveInput.setPad(_local_14, _local_15);
                };
            };
            sync();
        }

        private static function sync():void
        {
            var _local_2:Object;
            var _local_3:Object;
            if (stage == null)
            {
                return;
            };
            var _local_1:int;
            for (;_local_1 < NB;_local_1++)
            {
                if (down[_local_1] != held[_local_1])
                {
                    if (down[_local_1])
                    {
                        if (ACTIONS[_local_1] == "Dash")
                        {
                            codes[_local_1] = -1;
                            held[_local_1] = true;
                            MoveInput.requestDash();
                            continue;
                        };
                        _local_2 = (((!(game == null)) && (!(game.litePreference == null))) ? game.litePreference.data.keys : null);
                        _local_3 = ((_local_2 != null) ? _local_2[ACTIONS[_local_1]] : null);
                        if (_local_3 == null) continue;
                        codes[_local_1] = int(_local_3);
                        held[_local_1] = true;
                        fire(KeyboardEvent.KEY_DOWN, codes[_local_1]);
                    }
                    else
                    {
                        held[_local_1] = false;
                        if (codes[_local_1] >= 0)
                        {
                            fire(KeyboardEvent.KEY_UP, codes[_local_1]);
                        };
                    };
                };
            };
        }

        private static function fire(_arg_1:String, _arg_2:int):void
        {
            MoveInput.synth = true;
            try
            {
                stage.dispatchEvent(new KeyboardEvent(_arg_1, true, false, 0, _arg_2));
            }
            catch(e:Error)
            {
            };
            MoveInput.synth = false;
        }


    }
}//package liteAssets.mobile

