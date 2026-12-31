// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.mobile.QuestLayout

package liteAssets.mobile
{
    import flash.filters.GlowFilter;
    import flash.utils.Dictionary;
    import flash.text.TextField;
    import flash.display.DisplayObject;
    import flash.display.Shape;
    import flash.display.MovieClip;
    import flash.display.Sprite;
    import flash.geom.Rectangle;
    import flash.display.*;
    import flash.geom.*;
    import flash.text.*;
    import flash.utils.*;
    import flash.filters.*;

    public class QuestLayout 
    {

        private static const ROW_MIN:int = 34;
        public static const LIST_W:int = 282;
        private static const TEXT_IN:int = 10;
        private static const ROW_GAP:int = 4;
        private static const ROW_IN:int = 2;
        private static const TEXT_OUTLINE:GlowFilter = new GlowFilter(0, 1, 3, 3, 64, 1);
        private static const STEP_GAP:int = 8;
        private static const MIN_VIEW:int = 60;
        private static const PAD_NAME:String = "__touchPad";
        private static const ROWS_NAME:String = "__rowFaces";
        private static const HIT_NAME:String = "__qHit";
        private static const VIEW_NAME:String = "__qView";
        private static var trackH:Dictionary = new Dictionary(true);


        public static function rowH():int
        {
            return (Math.max(ROW_MIN, Mobile.touchPx(6)));
        }

        public static function row(_arg_1:MovieClip, _arg_2:int):void
        {
            var _local_3:int;
            var _local_4:TextField;
            var _local_5:DisplayObject;
            var _local_8:int;
            _local_3 = rowH();
            _arg_1.y = (_arg_2 * _local_3);
            _local_4 = (_arg_1.getChildByName("ti") as TextField);
            _local_5 = _arg_1.getChildByName("hit");
            var _local_6:int = (_local_3 - ROW_GAP);
            var _local_7:Number = ((_local_4 != null) ? (_local_4.y + ((_local_4.textHeight + 4) / 2)) : (_local_6 / 2));
            _local_8 = int(Math.round(((_local_6 / 2) - _local_7)));
            if (_local_4 != null)
            {
                _local_4.x = (_local_4.x + TEXT_IN);
                _local_4.y = (_local_4.y + _local_8);
                _local_4.filters = [TEXT_OUTLINE];
            };
            if (_local_5 != null)
            {
                _local_5.x = (_local_5.x + TEXT_IN);
                _local_5.y = (_local_5.y + _local_8);
            };
            var _local_9:DisplayObject = _arg_1.getChildByName(PAD_NAME);
            if (_local_9 != null)
            {
                _arg_1.removeChild(_local_9);
            };
            var _local_10:Shape = new Shape();
            _local_10.name = PAD_NAME;
            _local_10.graphics.beginFill(0, 0);
            _local_10.graphics.drawRect(-(_arg_1.x), 0, LIST_W, _local_3);
            _local_10.graphics.endFill();
            _arg_1.addChildAt(_local_10, 0);
        }

        public static function rows(_arg_1:MovieClip, _arg_2:int):void
        {
            var _local_8:int;
            var _local_10:Shape;
            var _local_3:DisplayObject = _arg_1.getChildByName("__rows");
            if (_local_3 != null)
            {
                _arg_1.removeChild(_local_3);
            };
            var _local_4:Sprite = (_arg_1.getChildByName(ROWS_NAME) as Sprite);
            if (_local_4 == null)
            {
                _local_4 = new Sprite();
                _local_4.name = ROWS_NAME;
                _local_4.mouseEnabled = false;
                _local_4.mouseChildren = false;
                _arg_1.addChildAt(_local_4, 0);
            };
            var _local_5:int = rowH();
            var _local_6:int = (LIST_W - (ROW_IN * 2));
            var _local_7:int = (_local_5 - ROW_GAP);
            while (_local_4.numChildren > _arg_2)
            {
                _local_4.removeChildAt((_local_4.numChildren - 1));
            };
            _local_8 = 0;
            while (_local_8 < _arg_2)
            {
                _local_10 = ((_local_8 < _local_4.numChildren) ? (_local_4.getChildAt(_local_8) as Shape) : null);
                if (_local_10 == null)
                {
                    _local_10 = new Shape();
                    _local_4.addChild(_local_10);
                };
                NativeArt.questFace(_local_10.graphics, _local_6, _local_7);
                _local_10.x = ROW_IN;
                _local_10.y = (_local_8 * _local_5);
                _local_8++;
            };
            var _local_9:DisplayObject = _arg_1.getChildByName("mHi");
            if (_local_9 != null)
            {
                _local_9.x = ROW_IN;
                _local_9.width = _local_6;
                _local_9.height = _local_7;
                _local_9.transform.colorTransform = new ColorTransform(0, 0, 0, 0.22, 244, 226, 125, 0);
            };
        }

        public static function fitStepper(_arg_1:MovieClip, _arg_2:DisplayObject):void
        {
            unfit(_arg_1);
            if (((_arg_1 == null) || (_arg_2 == null)))
            {
                return;
            };
            var _local_3:MovieClip = (_arg_1.getChildByName("scr") as MovieClip);
            var _local_4:DisplayObject = _arg_1.getChildByName("core");
            var _local_5:DisplayObject = _arg_1.getChildByName("bMask");
            var _local_6:DisplayObject = ((_local_3 != null) ? _local_3.getChildByName("b") : null);
            if ((((_local_4 == null) || (_local_5 == null)) || (_local_6 == null)))
            {
                return;
            };
            var _local_7:Number = _local_6.height;
            var _local_8:Number = (_local_3.y + _local_6.y);
            var _local_9:Number = Math.floor(Math.max(MIN_VIEW, ((_arg_2.y - STEP_GAP) - _local_8)));
            if (_local_9 >= _local_7)
            {
                return;
            };
            trackH[_local_6] = _local_7;
            _local_6.height = _local_9;
            var _local_10:Rectangle = _local_5.getBounds(_arg_1);
            var _local_11:Shape = new Shape();
            _local_11.name = VIEW_NAME;
            _local_11.graphics.beginFill(0, 1);
            _local_11.graphics.drawRect(_local_10.x, _local_8, _local_10.width, _local_9);
            _local_11.graphics.endFill();
            _local_11.visible = false;
            _arg_1.addChild(_local_11);
            _local_4.mask = _local_11;
        }

        public static function unfit(_arg_1:MovieClip):void
        {
            var _local_5:DisplayObject;
            if (_arg_1 == null)
            {
                return;
            };
            var _local_2:DisplayObject = _arg_1.getChildByName(VIEW_NAME);
            if (_local_2 != null)
            {
                _local_5 = _arg_1.getChildByName("core");
                if (((!(_local_5 == null)) && (_local_5.mask == _local_2)))
                {
                    _local_5.mask = null;
                };
                _arg_1.removeChild(_local_2);
            };
            var _local_3:MovieClip = (_arg_1.getChildByName("scr") as MovieClip);
            var _local_4:DisplayObject = ((_local_3 != null) ? _local_3.getChildByName("b") : null);
            if (((!(_local_4 == null)) && (!(trackH[_local_4] == undefined))))
            {
                _local_4.height = trackH[_local_4];
                delete trackH[_local_4];
            };
        }

        public static function detailHit(_arg_1:MovieClip, _arg_2:DisplayObject):void
        {
            if ((((!(Mobile.active)) || (_arg_1 == null)) || (_arg_2 == null)))
            {
                return;
            };
            var _local_3:DisplayObject = _arg_1.getChildByName(HIT_NAME);
            if (_local_3 != null)
            {
                _arg_1.removeChild(_local_3);
            };
            var _local_4:Rectangle = _arg_1.getBounds(_arg_1);
            var _local_5:Number = -10;
            var _local_6:Number = (((_arg_2.x - 2) - _arg_1.x) - _local_5);
            if (((_local_6 <= 0) || (_local_4.height <= 0)))
            {
                return;
            };
            var _local_7:Sprite = new Sprite();
            _local_7.name = HIT_NAME;
            _local_7.graphics.beginFill(0, 0);
            _local_7.graphics.drawRect(_local_5, Math.min(0, _local_4.y), _local_6, ((_local_4.bottom + 20) - Math.min(0, _local_4.y)));
            _local_7.graphics.endFill();
            _arg_1.addChildAt(_local_7, 0);
        }


    }
}//package liteAssets.mobile

