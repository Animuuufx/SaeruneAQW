// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//utils.ZSortItemPool

package utils
{
    import __AS3__.vec.Vector;
    import types.ZSortItem;
    import flash.display.MovieClip;
    import __AS3__.vec.*;
    import types.*;

    public class ZSortItemPool 
    {

        private static var _pool:Vector.<ZSortItem> = new Vector.<ZSortItem>();
        private static const MAX_SIZE:int = 100;


        public static function getItem(_arg_1:MovieClip, _arg_2:Number):ZSortItem
        {
            var _local_3:ZSortItem;
            if (_pool.length > 0)
            {
                _local_3 = _pool.pop();
                _local_3.mc = _arg_1;
                _local_3.oy = _arg_2;
                return (_local_3);
            };
            return (new ZSortItem(_arg_1, _arg_2));
        }

        public static function releaseItem(_arg_1:ZSortItem):void
        {
            if (((!(_arg_1 == null)) && (_pool.length < MAX_SIZE)))
            {
                _arg_1.mc = null;
                _pool.push(_arg_1);
            };
        }

        public static function releaseAll(_arg_1:Vector.<ZSortItem>):void
        {
            var _local_2:int = (_arg_1.length - 1);
            while (_local_2 >= 0)
            {
                releaseItem(_arg_1[_local_2]);
                _local_2--;
            };
        }

        public static function clear():void
        {
            _pool.length = 0;
        }


    }
}//package utils

