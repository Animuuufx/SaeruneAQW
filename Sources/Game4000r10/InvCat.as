// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//InvCat

package 
{
    public class InvCat 
    {

        public static const MISC_TYPES:Array = ["Item", "Note", "Quest Item", "Resource"];
        private static const NUMERIC_META:RegExp = /^\s*\d+\s*$/;
        private static const KEPT_AT_ZERO:int = 45739;


        public static function isClass(_arg_1:Object):Boolean
        {
            return ((!(_arg_1 == null)) && (_arg_1.sType == "Class"));
        }

        public static function isMisc(_arg_1:Object):Boolean
        {
            return (((!(_arg_1 == null)) && (MISC_TYPES.indexOf(_arg_1.sType) > -1)) && (!(((_arg_1.sType == "Item") && (!(_arg_1.sMeta == null))) && (NUMERIC_META.test(String(_arg_1.sMeta))))));
        }

        public static function isHouse(_arg_1:Object):Boolean
        {
            return ((!(_arg_1 == null)) && ((((((int(_arg_1.bHouse) == 1) || (_arg_1.bHouse === true)) || (_arg_1.sType == "House")) || (_arg_1.sType == "Wall Item")) || (_arg_1.sType == "Floor Item")) || (_arg_1.sType == "Guild")));
        }

        public static function isBag(_arg_1:Object):Boolean
        {
            return ((((!(_arg_1 == null)) && (!(isClass(_arg_1)))) && (!(isMisc(_arg_1)))) && (!(isHouse(_arg_1))));
        }

        public static function countBag(_arg_1:Array):int
        {
            var _local_3:Object;
            var _local_2:int;
            for each (_local_3 in _arg_1)
            {
                if (isBag(_local_3))
                {
                    _local_2++;
                };
            };
            return (_local_2);
        }

        public static function countMisc(_arg_1:Array):int
        {
            var _local_3:Object;
            var _local_2:int;
            for each (_local_3 in _arg_1)
            {
                if (isMisc(_local_3))
                {
                    _local_2++;
                };
            };
            return (_local_2);
        }

        public static function countClass(_arg_1:Array):int
        {
            var _local_3:Object;
            var _local_2:int;
            for each (_local_3 in _arg_1)
            {
                if (isClass(_local_3))
                {
                    _local_2++;
                };
            };
            return (_local_2);
        }

        public static function owned(_arg_1:Array, _arg_2:int):Object
        {
            var _local_3:Object;
            for each (_local_3 in _arg_1)
            {
                if (((!(_local_3 == null)) && (int(_local_3.ItemID) == _arg_2)))
                {
                    return (_local_3);
                };
            };
            return (null);
        }

        public static function isFullFor(_arg_1:Array, _arg_2:Object, _arg_3:int, _arg_4:int=0):Boolean
        {
            if (((_arg_2 == null) || (isClass(_arg_2))))
            {
                return (false);
            };
            var _local_5:Object = owned(_arg_1, int(_arg_2.ItemID));
            if (((!(_local_5 == null)) && (int(_local_5.iQty) < int(_local_5.iStk))))
            {
                return (false);
            };
            if (isMisc(_arg_2))
            {
                return ((_local_5 == null) && ((countMisc(_arg_1) - _arg_4) >= _arg_3));
            };
            return ((countBag(_arg_1) - _arg_4) >= _arg_3);
        }

        public static function poolOf(_arg_1:Object):String
        {
            if (isClass(_arg_1))
            {
                return ("class");
            };
            if (isHouse(_arg_1))
            {
                return ("house");
            };
            return ((isMisc(_arg_1)) ? "misc" : "bag");
        }

        public static function freedBy(_arg_1:Array, _arg_2:Object, _arg_3:int):int
        {
            var _local_8:Object;
            var _local_10:Number;
            var _local_11:Object;
            if (((_arg_2 == null) || (!(owned(_arg_1, int(_arg_2.ItemID)) == null))))
            {
                return (0);
            };
            var _local_4:String = poolOf(_arg_2);
            if (((!(_local_4 == "bag")) && (!(_local_4 == "misc"))))
            {
                return (0);
            };
            var _local_5:Number = Number(_arg_2.iQty);
            if (!(_local_5 > 0))
            {
                _local_5 = 1;
            };
            var _local_6:Number = Math.max(1, Math.floor((_arg_3 / _local_5)));
            var _local_7:int;
            var _local_9:Boolean;
            if (_arg_2.turnin != null)
            {
                for each (_local_11 in _arg_2.turnin)
                {
                    _local_10 = (Number(_local_11.iQty) * _local_6);
                    if (((isToken(_arg_2)) && (int(_local_11.ItemID) == int(_arg_2.TokID))))
                    {
                        _local_9 = true;
                        _local_10 = (_local_10 + tokenNeed(_arg_2, _arg_3));
                    };
                    _local_8 = owned(_arg_1, int(_local_11.ItemID));
                    if (((((!(_local_8 == null)) && (!(int(_local_11.ItemID) == KEPT_AT_ZERO))) && (poolOf(_local_8) == _local_4)) && ((_local_8.sES == "ar") || (int(_local_8.iQty) <= _local_10))))
                    {
                        _local_7++;
                    };
                };
            };
            if ((((isToken(_arg_2)) && (!(_local_9))) && (!(int(_arg_2.TokID) == KEPT_AT_ZERO))))
            {
                _local_8 = owned(_arg_1, int(_arg_2.TokID));
                if ((((!(_local_8 == null)) && (poolOf(_local_8) == _local_4)) && (int(_local_8.iQty) <= tokenNeed(_arg_2, _arg_3))))
                {
                    _local_7++;
                };
            };
            return (_local_7);
        }

        public static function fullMsg(_arg_1:Object):String
        {
            return ((isMisc(_arg_1)) ? "Misc Inventory Full!" : "Inventory Full!");
        }

        public static function isQuestLocked(_arg_1:Object, _arg_2:Object):Boolean
        {
            try
            {
                if ((((!(_arg_1.iQSindex == null)) && (Number(_arg_1.iQSindex) >= 0)) && (Number(_arg_2.getQuestValue(_arg_1.iQSindex)) < Number(_arg_1.iQSvalue))))
                {
                    return (true);
                };
            }
            catch(e:Error)
            {
            };
            return (false);
        }

        public static function isOwned(_arg_1:Object, _arg_2:Object):Boolean
        {
            var _local_3:Object;
            try
            {
                _local_3 = _arg_2.invTree[int(_arg_1.ItemID)];
                if (((!(_local_3 == null)) && (int(_local_3.iQty) > 0)))
                {
                    return (true);
                };
                return ((!(_arg_2.bankinfo == null)) && (_arg_2.bankinfo.isItemInBank(int(_arg_1.ItemID))));
            }
            catch(e:Error)
            {
            };
            return (false);
        }

        public static function isToken(_arg_1:Object):Boolean
        {
            return (((!(_arg_1 == null)) && (Number(_arg_1.TokID) > 0)) && (Number(_arg_1.TokQty) > 0));
        }

        public static function tokenHave(_arg_1:Object, _arg_2:Object):int
        {
            var _local_3:Object;
            try
            {
                _local_3 = _arg_2.invTree[int(_arg_1.TokID)];
                if (_local_3 != null)
                {
                    return (int(_local_3.iQty));
                };
            }
            catch(e:Error)
            {
            };
            return (0);
        }

        public static function tokenName(_arg_1:Object, _arg_2:Object):String
        {
            var _local_3:Object;
            if (((!(_arg_1.TokName == null)) && (String(_arg_1.TokName).length > 0)))
            {
                return (String(_arg_1.TokName));
            };
            try
            {
                _local_3 = _arg_2.invTree[int(_arg_1.TokID)];
                if (((!(_local_3 == null)) && (!(_local_3.sName == null))))
                {
                    return (String(_local_3.sName));
                };
            }
            catch(e:Error)
            {
            };
            return ("Item #" + int(_arg_1.TokID));
        }

        public static function tokenNeed(_arg_1:Object, _arg_2:int):int
        {
            var _local_3:Number = Number(_arg_1.iQty);
            if (!(_local_3 > 0))
            {
                _local_3 = 1;
            };
            return (int((Number(_arg_1.TokQty) * Math.max(1, Math.floor((_arg_2 / _local_3))))));
        }


    }
}//package 

