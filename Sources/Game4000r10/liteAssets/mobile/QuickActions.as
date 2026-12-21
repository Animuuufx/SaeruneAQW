// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.mobile.QuickActions

package liteAssets.mobile
{
    import flash.events.EventDispatcher;
    import flash.events.*;

    public class QuickActions 
    {

        public static const OFF:int = 0;
        public static const TRAY:int = 1;
        public static const BUTTON:int = 2;
        public static const events:EventDispatcher = new EventDispatcher();
        private static const SKIP:Object = {
            "Auto Attack":1,
            "Skill 1":1,
            "Skill 2":1,
            "Skill 3":1,
            "Skill 4":1,
            "Skill 5":1,
            "Move Up":1,
            "Move Left":1,
            "Move Down":1,
            "Move Right":1,
            "World Camera's Hide":1
        };
        private static const SHORT:Object = {
            "Target Random Monster":"Target",
            "Cancel Target":"Untarget",
            "Travel Menu's Travel":"Travel",
            "Camera Tool":"Camera",
            "World Camera":"World Cam",
            "Quest Log":"Quests",
            "Friends List":"Friends",
            "Friendships UI":"Friendships",
            "Character Panel":"Character",
            "Player HP Bar":"HP Bars",
            "Stats Overview":"Stats",
            "Battle Analyzer":"Analyzer",
            "Battle Analyzer Toggle":"Analyze",
            "Custom Drops UI":"Drops",
            "Decline All Drops":"Decline All",
            "Hide Monsters":"Hide Mons",
            "@ Debugger - Cell Menu":"Cells",
            "@ Debugger - Packet Logger":"Packets"
        };


        public static function eligible(_arg_1:String):Boolean
        {
            if (_arg_1 == "Custom Drops UI")
            {
                return (!(Mobile.useDropTray));
            };
            return (SKIP[_arg_1] == null);
        }

        public static function label(_arg_1:String):String
        {
            var _local_2:String = SHORT[_arg_1];
            return ((_local_2 != null) ? _local_2 : _arg_1);
        }

        private static function opts():Object
        {
            var _local_1:Object;
            try
            {
                _local_1 = Mobile.game.litePreference.data;
                if (_local_1.dOptions == null)
                {
                    _local_1.dOptions = {};
                };
                return (_local_1.dOptions);
            }
            catch(e:Error)
            {
            };
            return ({});
        }

        private static function list(_arg_1:String):Array
        {
            var _local_2:Object = opts();
            var _local_3:Array = (_local_2[_arg_1] as Array);
            if (_local_3 == null)
            {
                _local_3 = [];
                _local_2[_arg_1] = _local_3;
            };
            return (_local_3);
        }

        public static function get tray():Array
        {
            return (list("qaTray"));
        }

        public static function get buttons():Array
        {
            return (list("qaBtns"));
        }

        public static function get left():Boolean
        {
            return (opts().qaLeft == true);
        }

        public static function set left(_arg_1:Boolean):void
        {
            if (left == _arg_1)
            {
                return;
            };
            opts().qaLeft = _arg_1;
            changed();
        }

        public static function get expanded():Boolean
        {
            return (opts().qaOpen == true);
        }

        public static function set expanded(_arg_1:Boolean):void
        {
            if (expanded == _arg_1)
            {
                return;
            };
            opts().qaOpen = _arg_1;
            flush();
        }

        public static function modeOf(_arg_1:String):int
        {
            if (tray.indexOf(_arg_1) >= 0)
            {
                return (TRAY);
            };
            if (buttons.indexOf(_arg_1) >= 0)
            {
                return (BUTTON);
            };
            return (OFF);
        }

        public static function setMode(_arg_1:String, _arg_2:int):void
        {
            var _local_6:Object;
            if (modeOf(_arg_1) == _arg_2)
            {
                return;
            };
            var _local_3:Array = tray;
            var _local_4:Array = buttons;
            var _local_5:int = _local_3.indexOf(_arg_1);
            if (_local_5 >= 0)
            {
                _local_3.splice(_local_5, 1);
            };
            _local_5 = _local_4.indexOf(_arg_1);
            if (_local_5 >= 0)
            {
                _local_4.splice(_local_5, 1);
            };
            if (_arg_2 == TRAY)
            {
                _local_3.push(_arg_1);
            }
            else
            {
                if (_arg_2 == BUTTON)
                {
                    _local_4.push(_arg_1);
                };
            };
            if (_arg_2 != BUTTON)
            {
                _local_6 = opts().posQaBtns;
                if (_local_6 != null)
                {
                    delete _local_6[_arg_1];
                };
            };
            changed();
        }

        public static function clear():void
        {
            var _local_1:Object = opts();
            _local_1.qaTray = [];
            _local_1.qaBtns = [];
            delete _local_1.posQaBtns;
            changed();
        }

        public static function run(_arg_1:String):void
        {
            try
            {
                Mobile.game.runBind(_arg_1);
            }
            catch(e:Error)
            {
            };
        }

        private static function changed():void
        {
            flush();
            events.dispatchEvent(new Event(Event.CHANGE));
        }

        private static function flush():void
        {
            try
            {
                Mobile.game.litePreference.flush();
            }
            catch(e:Error)
            {
            };
        }


    }
}//package liteAssets.mobile

