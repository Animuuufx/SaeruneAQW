// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.draw.FavStore

package liteAssets.draw
{
    import flash.display.MovieClip;
    import flash.display.Graphics;
    import flash.display.Shape;
    import flash.display.*;
    import flash.utils.*;

    public class FavStore 
    {

        public static const GOLD:uint = 16762951;
        public static const GOLD_DARK:uint = 10119698;
        private static const TOGGLE_GAP:int = 200;
        private static const SIN72:Number = 0.9510565;
        private static const STAR_H:Number = 1.809017;
        public static var version:int = 0;
        public static var count:int = 0;
        private static var favs:Object = {};
        private static var listeners:Array = [];
        private static var lastToggle:int = -1000;
        private static var key:String = null;


        public static function has(_arg_1:*):Boolean
        {
            return ((count > 0) && (favs[int(_arg_1)] === true));
        }

        public static function addListener(_arg_1:Function):void
        {
            if (listeners.indexOf(_arg_1) < 0)
            {
                listeners.push(_arg_1);
            };
        }

        public static function removeListener(_arg_1:Function):void
        {
            var _local_2:int = listeners.indexOf(_arg_1);
            if (_local_2 > -1)
            {
                listeners.splice(_local_2, 1);
            };
        }

        private static function changed():void
        {
            var _local_2:Function;
            version++;
            var _local_1:Array = listeners.concat();
            for each (_local_2 in _local_1)
            {
                try
                {
                    (_local_2());
                }
                catch(e:Error)
                {
                };
            };
        }

        private static function setFav(_arg_1:int, _arg_2:Boolean):void
        {
            if (_arg_1 <= 0)
            {
                return;
            };
            if (_arg_2)
            {
                if (favs[_arg_1] !== true)
                {
                    favs[_arg_1] = true;
                    count++;
                };
            }
            else
            {
                if (favs[_arg_1] === true)
                {
                    delete favs[_arg_1];
                    count--;
                };
            };
        }

        public static function reset():void
        {
            favs = {};
            count = 0;
            key = null;
            lastToggle = -1000;
            changed();
        }

        public static function load(rootClass:MovieClip):void
        {
            var cid:int;
            var all:Object;
            var list:Array;
            var v:* = undefined;
            favs = {};
            count = 0;
            key = null;
            try
            {
                cid = int(rootClass.world.myAvatar.objData.CharID);
                if (cid > 0)
                {
                    key = String(cid);
                    all = rootClass.litePreference.data.favs;
                    list = ((all != null) ? (all[key] as Array) : null);
                    if (list != null)
                    {
                        for each (v in list)
                        {
                            setFav(int(v), true);
                        };
                    };
                };
            }
            catch(e:Error)
            {
                key = null;
            };
            changed();
        }

        private static function save(_arg_1:MovieClip):void
        {
            var _local_2:Array;
            var _local_3:String;
            var _local_4:Object;
            if (key == null)
            {
                return;
            };
            try
            {
                _local_2 = [];
                for (_local_3 in favs)
                {
                    _local_2.push(int(_local_3));
                };
                _local_4 = _arg_1.litePreference.data;
                if (_local_4.favs == null)
                {
                    _local_4.favs = {};
                };
                if (_local_2.length > 0)
                {
                    _local_4.favs[key] = _local_2;
                }
                else
                {
                    delete _local_4.favs[key];
                };
                _arg_1.litePreference.flush();
            }
            catch(e:Error)
            {
            };
        }

        public static function inInventory(_arg_1:Object, _arg_2:MovieClip):Boolean
        {
            var _local_5:Object;
            if (((((_arg_1 == null) || (_arg_2 == null)) || (_arg_2.world == null)) || (_arg_2.world.myAvatar == null)))
            {
                return (false);
            };
            var _local_3:Array = (_arg_2.world.myAvatar.items as Array);
            if (_local_3 == null)
            {
                return (false);
            };
            var _local_4:int = int(_arg_1.ItemID);
            for each (_local_5 in _local_3)
            {
                if (((!(_local_5 == null)) && (int(_local_5.ItemID) == _local_4)))
                {
                    return (true);
                };
            };
            return (false);
        }

        public static function toggle(_arg_1:Object, _arg_2:MovieClip):void
        {
            if ((((_arg_1 == null) || (_arg_2 == null)) || (_arg_2.world == null)))
            {
                return;
            };
            var _local_3:int = int(_arg_1.ItemID);
            if (_local_3 <= 0)
            {
                return;
            };
            var _local_4:int = getTimer();
            if ((_local_4 - lastToggle) < TOGGLE_GAP)
            {
                return;
            };
            if (key == null)
            {
                load(_arg_2);
            };
            if (key == null)
            {
                return;
            };
            var _local_5:* = (!(has(_local_3)));
            if (((_local_5) && (!(inInventory(_arg_1, _arg_2)))))
            {
                _arg_2.MsgBox.notify("Move this item to your inventory to favorite it.");
                return;
            };
            lastToggle = _local_4;
            setFav(_local_3, _local_5);
            changed();
            save(_arg_2);
        }

        public static function notifyLocked(_arg_1:MovieClip, _arg_2:String):void
        {
            _arg_1.MsgBox.notify((("Unfavorite this item before " + _arg_2) + " it."));
        }

        public static function drawStar(_arg_1:Graphics, _arg_2:Number, _arg_3:Number, _arg_4:Number):void
        {
            var _local_5:int;
            var _local_6:Number;
            var _local_7:Number;
            var _local_8:Number = (_arg_4 * 0.382);
            _local_5 = 0;
            while (_local_5 < 10)
            {
                _local_6 = ((-(Math.PI) / 2) + ((_local_5 * Math.PI) / 5));
                _local_7 = (((_local_5 % 2) == 0) ? _arg_4 : _local_8);
                if (_local_5 == 0)
                {
                    _arg_1.moveTo((_arg_2 + (Math.cos(_local_6) * _local_7)), (_arg_3 + (Math.sin(_local_6) * _local_7)));
                }
                else
                {
                    _arg_1.lineTo((_arg_2 + (Math.cos(_local_6) * _local_7)), (_arg_3 + (Math.sin(_local_6) * _local_7)));
                };
                _local_5++;
            };
            _arg_1.lineTo(_arg_2, (_arg_3 - _arg_4));
        }

        public static function starShape(_arg_1:Number):Shape
        {
            var _local_2:Shape = new Shape();
            var _local_3:Number = (_arg_1 / STAR_H);
            var _local_4:Graphics = _local_2.graphics;
            _local_4.lineStyle(1, GOLD_DARK, 1, true);
            _local_4.beginFill(GOLD);
            drawStar(_local_4, (_local_3 * SIN72), _local_3, _local_3);
            _local_4.endFill();
            return (_local_2);
        }


    }
}//package liteAssets.draw

