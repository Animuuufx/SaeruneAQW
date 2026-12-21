// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.mobile.NativeArt

package liteAssets.mobile
{
    import flash.display.BitmapData;
    import flash.geom.Rectangle;
    import flash.display.DisplayObject;
    import flash.display.DisplayObjectContainer;
    import flash.geom.Matrix;
    import flash.display.Graphics;
    import flash.display.SimpleButton;
    import flash.display.*;
    import flash.geom.*;

    public class NativeArt 
    {

        public static const K:Number = 2;
        public static const MENU_X:Number = 16;
        public static const MENU_Y:Number = 15;
        public static const QB_IN:Number = 7;
        private static const MENU_NAMES:Array = ["btnBag", "btnOption", "btnMap", "btnRest", "btnBook", "btnMenu"];
        private static const SKIP:Object = {
            "ti":1,
            "fx":1,
            "__touchPad":1
        };
        private static var menuUp:BitmapData;
        private static var menuDown:BitmapData;
        private static var qBtn:BitmapData;


        public static function menu(_arg_1:Boolean):BitmapData
        {
            if (menuUp == null)
            {
                captureMenu();
            };
            return (((_arg_1) && (!(menuDown == null))) ? menuDown : menuUp);
        }

        public static function get questButton():BitmapData
        {
            return (qBtn);
        }

        public static function captureQuestButton(src:DisplayObjectContainer):void
        {
            var hidden:Array;
            var r:Rectangle;
            var i:int;
            var c:DisplayObject;
            if (((!(qBtn == null)) || (src == null)))
            {
                return;
            };
            hidden = [];
            try
            {
                r = artBounds(src, src);
                if ((((r == null) || (r.width < ((QB_IN * 2) + 4))) || (r.height < ((QB_IN * 2) + 4))))
                {
                    return;
                };
                i = 0;
                while (i < src.numChildren)
                {
                    c = src.getChildAt(i);
                    if (((SKIP[c.name] == 1) && (c.visible)))
                    {
                        c.visible = false;
                        hidden.push(c);
                    };
                    i = (i + 1);
                };
                qBtn = snap(src, r, null);
            }
            catch(e:Error)
            {
                qBtn = null;
            };
            var j:int;
            while (j < hidden.length)
            {
                DisplayObject(hidden[j]).visible = true;
                j = (j + 1);
            };
        }

        public static function artBounds(_arg_1:DisplayObjectContainer, _arg_2:DisplayObject):Rectangle
        {
            var _local_5:DisplayObject;
            var _local_6:Rectangle;
            var _local_3:Rectangle;
            var _local_4:int;
            while (_local_4 < _arg_1.numChildren)
            {
                _local_5 = _arg_1.getChildAt(_local_4);
                if (SKIP[_local_5.name] != 1)
                {
                    _local_6 = _local_5.getBounds(_arg_2);
                    if (!((_local_6.width <= 0) || (_local_6.height <= 0)))
                    {
                        _local_3 = ((_local_3 == null) ? _local_6 : _local_3.union(_local_6));
                    };
                };
                _local_4++;
            };
            return (_local_3);
        }

        public static function slice(_arg_1:Graphics, _arg_2:BitmapData, _arg_3:Number, _arg_4:Number, _arg_5:Number, _arg_6:Number, _arg_7:Number, _arg_8:Number, _arg_9:Number=1):void
        {
            var _local_16:int;
            var _local_17:Number;
            var _local_18:Number;
            var _local_19:Number;
            var _local_20:Number;
            var _local_21:Number;
            var _local_22:Number;
            var _local_10:Array = [0, (_arg_5 * K), (_arg_2.width - (_arg_7 * K)), _arg_2.width];
            var _local_11:Array = [0, (_arg_6 * K), (_arg_2.height - (_arg_8 * K)), _arg_2.height];
            var _local_12:Array = [0, (_arg_5 * _arg_9), (_arg_3 - (_arg_7 * _arg_9)), _arg_3];
            var _local_13:Array = [0, (_arg_6 * _arg_9), (_arg_4 - (_arg_8 * _arg_9)), _arg_4];
            var _local_14:Matrix = new Matrix();
            var _local_15:int;
            while (_local_15 < 3)
            {
                _local_16 = 0;
                while (_local_16 < 3)
                {
                    _local_17 = (_local_12[(_local_16 + 1)] - _local_12[_local_16]);
                    _local_18 = (_local_13[(_local_15 + 1)] - _local_13[_local_15]);
                    _local_19 = (_local_10[(_local_16 + 1)] - _local_10[_local_16]);
                    _local_20 = (_local_11[(_local_15 + 1)] - _local_11[_local_15]);
                    if (!((((_local_17 <= 0) || (_local_18 <= 0)) || (_local_19 <= 0)) || (_local_20 <= 0)))
                    {
                        _local_21 = (_local_17 / _local_19);
                        _local_22 = (_local_18 / _local_20);
                        _local_14.setTo(_local_21, 0, 0, _local_22, (_local_12[_local_16] - (_local_10[_local_16] * _local_21)), (_local_13[_local_15] - (_local_11[_local_15] * _local_22)));
                        _arg_1.beginBitmapFill(_arg_2, _local_14, false, true);
                        _arg_1.drawRect(_local_12[_local_16], _local_13[_local_15], _local_17, _local_18);
                        _arg_1.endFill();
                    };
                    _local_16++;
                };
                _local_15++;
            };
        }

        public static function menuFace(_arg_1:Graphics, _arg_2:Number, _arg_3:Number, _arg_4:Boolean):void
        {
            _arg_1.clear();
            var _local_5:BitmapData = menu(_arg_4);
            var _local_6:Number = ((_local_5 != null) ? (_local_5.width / K) : 47);
            var _local_7:Number = ((_local_5 != null) ? (_local_5.height / K) : 43);
            var _local_8:Number = Math.min((_arg_2 / _local_6), (_arg_3 / _local_7), ((_arg_2 - 4) / (MENU_X * 2)), ((_arg_3 - 4) / (MENU_Y * 2)));
            if (_local_5 != null)
            {
                slice(_arg_1, _local_5, _arg_2, _arg_3, MENU_X, MENU_Y, MENU_X, MENU_Y, _local_8);
                return;
            };
            var _local_9:Number = Math.round((MENU_X * _local_8));
            var _local_10:Matrix = new Matrix();
            _arg_1.beginFill(0x303030);
            _arg_1.drawRoundRect(0, 0, _arg_2, _arg_3, (_local_9 * 2), (_local_9 * 2));
            _arg_1.endFill();
            _local_10.createGradientBox((_arg_2 - 4), (_arg_3 - 4), (Math.PI / 2), 2, 2);
            _arg_1.beginGradientFill(GradientType.LINEAR, [0x8C8C8C, 0x6E6E6E, 0x434343, 0x1E1E1E], [1, 1, 1, 1], [0, 96, 104, 0xFF], _local_10);
            _arg_1.drawRoundRect(2, 2, (_arg_2 - 4), (_arg_3 - 4), ((_local_9 * 2) - 4), ((_local_9 * 2) - 4));
            _arg_1.endFill();
        }

        public static function questFace(_arg_1:Graphics, _arg_2:Number, _arg_3:Number):void
        {
            _arg_1.clear();
            var _local_4:Number = Math.min(1, ((_arg_2 - 2) / (QB_IN * 2)), ((_arg_3 - 2) / (QB_IN * 2)));
            if (qBtn != null)
            {
                slice(_arg_1, qBtn, _arg_2, _arg_3, QB_IN, QB_IN, QB_IN, QB_IN, _local_4);
                return;
            };
            _arg_1.beginFill(13673792);
            _arg_1.drawRoundRect(0, 0, _arg_2, _arg_3, 10, 10);
            _arg_1.endFill();
            _arg_1.beginFill(16048765);
            _arg_1.drawRoundRect(1, 1, (_arg_2 - 2), (_arg_3 - 2), 8, 8);
            _arg_1.endFill();
            var _local_5:Matrix = new Matrix();
            _local_5.createGradientBox((_arg_2 - 4), (_arg_3 - 4), (Math.PI / 2), 2, 2);
            _arg_1.beginGradientFill(GradientType.LINEAR, [0x3A3A3A, 0x101010, 65793], [1, 1, 1], [0, 120, 0xFF], _local_5);
            _arg_1.drawRoundRect(2, 2, (_arg_2 - 4), (_arg_3 - 4), 6, 6);
            _arg_1.endFill();
        }

        private static function captureMenu():void
        {
            var mm:DisplayObjectContainer;
            var i:int;
            var b:SimpleButton;
            try
            {
                mm = (Mobile.game.ui.mcInterface.mcMenu as DisplayObjectContainer);
                if (mm == null)
                {
                    return;
                };
                i = 0;
                while (((i < MENU_NAMES.length) && (menuUp == null)))
                {
                    b = (mm.getChildByName(MENU_NAMES[i]) as SimpleButton);
                    if (b != null)
                    {
                        menuUp = base(b.upState);
                        if (menuUp != null)
                        {
                            menuDown = base(b.downState);
                        };
                    };
                    i = (i + 1);
                };
            }
            catch(e:Error)
            {
                menuUp = null;
                menuDown = null;
            };
        }

        private static function base(_arg_1:DisplayObject):BitmapData
        {
            var _local_2:DisplayObjectContainer = (_arg_1 as DisplayObjectContainer);
            if (((_local_2 == null) || (_local_2.numChildren < 2)))
            {
                return (null);
            };
            var _local_3:DisplayObject = _local_2.getChildAt(0);
            var _local_4:Rectangle = _local_3.getBounds(_local_2);
            if (((_local_4.width < ((MENU_X * 2) + 4)) || (_local_4.height < ((MENU_Y * 2) + 4))))
            {
                return (null);
            };
            return (snap(_local_3, _local_4, _local_3.transform.matrix));
        }

        private static function snap(_arg_1:DisplayObject, _arg_2:Rectangle, _arg_3:Matrix):BitmapData
        {
            var _local_4:Matrix = ((_arg_3 != null) ? _arg_3.clone() : new Matrix());
            _local_4.translate(-(_arg_2.x), -(_arg_2.y));
            _local_4.scale(K, K);
            var _local_5:BitmapData = new BitmapData(Math.ceil((_arg_2.width * K)), Math.ceil((_arg_2.height * K)), true, 0);
            _local_5.drawWithQuality(_arg_1, _local_4, ((_arg_3 != null) ? _arg_1.transform.colorTransform : null), null, null, true, StageQuality.HIGH);
            if (_local_5.getColorBoundsRect(0xFF000000, 0, false).isEmpty())
            {
                _local_5.dispose();
                return (null);
            };
            return (_local_5);
        }


    }
}//package liteAssets.mobile

