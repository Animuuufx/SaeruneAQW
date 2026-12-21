// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.mobile.TouchTargets

package liteAssets.mobile
{
    import flash.utils.Dictionary;
    import flash.display.DisplayObjectContainer;
    import flash.display.DisplayObject;
    import flash.geom.Rectangle;
    import flash.display.Shape;
    import flash.display.InteractiveObject;
    import flash.display.SimpleButton;
    import flash.geom.Matrix;
    import flash.geom.Point;
    import flash.display.*;
    import flash.geom.*;
    import flash.utils.*;

    public class TouchTargets 
    {

        private static const NAME:String = "__touchPad";
        private static const origs:Dictionary = new Dictionary(true);


        public static function pad(_arg_1:InteractiveObject, _arg_2:Number=0, _arg_3:Number=0, _arg_4:Rectangle=null):void
        {
            if (((!(Mobile.active)) || (_arg_1 == null)))
            {
                return;
            };
            if (!(_arg_2 > 0))
            {
                _arg_2 = phys(_arg_1.scaleX);
            };
            if (!(_arg_3 > 0))
            {
                _arg_3 = phys(_arg_1.scaleY);
            };
            if ((_arg_1 is SimpleButton))
            {
                padButton((_arg_1 as SimpleButton), _arg_2, _arg_3, _arg_4);
                return;
            };
            var _local_5:DisplayObjectContainer = (_arg_1 as DisplayObjectContainer);
            if (_local_5 == null)
            {
                return;
            };
            var _local_6:DisplayObject = _local_5.getChildByName(NAME);
            if (_local_6 != null)
            {
                _local_5.removeChild(_local_6);
            };
            var _local_7:Rectangle = area(_arg_1, _local_5.getBounds(_local_5), _arg_2, _arg_3, _arg_4);
            if (_local_7 == null)
            {
                return;
            };
            var _local_8:Shape = new Shape();
            _local_8.name = NAME;
            _local_8.graphics.beginFill(0, 0);
            _local_8.graphics.drawRect(_local_7.x, _local_7.y, _local_7.width, _local_7.height);
            _local_8.graphics.endFill();
            _local_5.addChildAt(_local_8, 0);
        }

        public static function unpad(_arg_1:InteractiveObject):void
        {
            var _local_4:SimpleButton;
            var _local_5:DisplayObject;
            if (_arg_1 == null)
            {
                return;
            };
            if ((_arg_1 is SimpleButton))
            {
                _local_4 = (_arg_1 as SimpleButton);
                _local_5 = (origs[_local_4] as DisplayObject);
                if (_local_5 != null)
                {
                    _local_4.hitTestState = _local_5;
                    delete origs[_local_4];
                };
                return;
            };
            var _local_2:DisplayObjectContainer = (_arg_1 as DisplayObjectContainer);
            if (_local_2 == null)
            {
                return;
            };
            var _local_3:DisplayObject = _local_2.getChildByName(NAME);
            if (_local_3 != null)
            {
                _local_2.removeChild(_local_3);
            };
        }

        private static function phys(_arg_1:Number):Number
        {
            _arg_1 = Math.abs(_arg_1);
            return (Mobile.touchPx(9) / ((_arg_1 > 0) ? _arg_1 : 1));
        }

        private static function area(_arg_1:DisplayObject, _arg_2:Rectangle, _arg_3:Number, _arg_4:Number, _arg_5:Rectangle):Rectangle
        {
            if (((_arg_2.width <= 0) || (_arg_2.height <= 0)))
            {
                return (null);
            };
            var _local_6:Number = Math.max(_arg_2.width, _arg_3);
            var _local_7:Number = Math.max(_arg_2.height, _arg_4);
            var _local_8:Rectangle = new Rectangle((_arg_2.x - ((_local_6 - _arg_2.width) / 2)), (_arg_2.y - ((_local_7 - _arg_2.height) / 2)), _local_6, _local_7);
            if (_arg_5 == null)
            {
                return (_local_8);
            };
            var _local_9:Rectangle = toLocal(_arg_1, _arg_5);
            _local_8.x = Math.max(Math.min(_local_8.x, (_local_9.right - _local_8.width)), _local_9.x);
            _local_8.x = Math.max(Math.min(_local_8.x, _arg_2.x), (_arg_2.right - _local_8.width));
            _local_8.y = Math.max(Math.min(_local_8.y, (_local_9.bottom - _local_8.height)), _local_9.y);
            _local_8.y = Math.max(Math.min(_local_8.y, _arg_2.y), (_arg_2.bottom - _local_8.height));
            _local_8 = _local_8.intersection(_local_9);
            return ((_local_8.isEmpty()) ? _arg_2.clone() : _local_8.union(_arg_2));
        }

        private static function toLocal(_arg_1:DisplayObject, _arg_2:Rectangle):Rectangle
        {
            var _local_3:Matrix = _arg_1.transform.matrix;
            if (_local_3 == null)
            {
                return (_arg_2.clone());
            };
            _local_3.invert();
            return (span(_arg_2, _local_3));
        }

        internal static function span(_arg_1:Rectangle, _arg_2:Matrix):Rectangle
        {
            var _local_3:Point = _arg_2.transformPoint(_arg_1.topLeft);
            var _local_4:Point = _arg_2.transformPoint(_arg_1.bottomRight);
            var _local_5:Point = _arg_2.transformPoint(new Point(_arg_1.right, _arg_1.y));
            var _local_6:Point = _arg_2.transformPoint(new Point(_arg_1.x, _arg_1.bottom));
            var _local_7:Number = Math.min(_local_3.x, _local_4.x, _local_5.x, _local_6.x);
            var _local_8:Number = Math.min(_local_3.y, _local_4.y, _local_5.y, _local_6.y);
            return (new Rectangle(_local_7, _local_8, (Math.max(_local_3.x, _local_4.x, _local_5.x, _local_6.x) - _local_7), (Math.max(_local_3.y, _local_4.y, _local_5.y, _local_6.y) - _local_8)));
        }

        private static function padButton(_arg_1:SimpleButton, _arg_2:Number, _arg_3:Number, _arg_4:Rectangle):void
        {
            var _local_5:DisplayObject = (origs[_arg_1] as DisplayObject);
            if (_local_5 == null)
            {
                _local_5 = _arg_1.hitTestState;
                origs[_arg_1] = _local_5;
            };
            var _local_6:Rectangle = _local_5.getBounds(_local_5);
            var _local_7:Matrix = _local_5.transform.matrix;
            if (_local_7 != null)
            {
                _local_6 = span(_local_6, _local_7);
            };
            var _local_8:Rectangle = area(_arg_1, _local_6, _arg_2, _arg_3, _arg_4);
            if (_local_8 == null)
            {
                return;
            };
            var _local_9:Shape = new Shape();
            _local_9.graphics.beginFill(0, 1);
            _local_9.graphics.drawRect(_local_8.x, _local_8.y, _local_8.width, _local_8.height);
            _local_9.graphics.endFill();
            _arg_1.hitTestState = _local_9;
        }


    }
}//package liteAssets.mobile

