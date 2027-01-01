// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.listOptionsItem.RowHeader

package liteAssets.listOptionsItem
{
    import flash.display.Sprite;
    import flash.text.TextField;
    import flash.text.TextFormat;
    import liteAssets.draw.*;
    import flash.filters.*;

    public class RowHeader extends Sprite 
    {

        public static const H:int = 26;

        public function RowHeader(_arg_1:String, _arg_2:int)
        {
            var _local_3:TextField;
            super();
            mouseEnabled = false;
            mouseChildren = false;
            _local_3 = MailArt.tf(11, 0xE0B300, true);
            var _local_4:TextFormat = _local_3.defaultTextFormat;
            _local_4.letterSpacing = 1.5;
            _local_3.defaultTextFormat = _local_4;
            _local_3.filters = [new DropShadowFilter(1, 90, 0, 0.8, 2, 2, 1, 1)];
            _local_3.text = _arg_1.toUpperCase();
            _local_3.x = 4;
            _local_3.y = (Math.round(((H - _local_3.height) / 2)) + 1);
            addChild(_local_3);
            var _local_5:int = Math.round(((_local_3.x + _local_3.width) + 8));
            var _local_6:int = int((Math.round((H / 2)) + 1));
            graphics.beginFill(13145646, 0.45);
            graphics.drawRect(_local_5, _local_6, Math.max(0, ((_arg_2 - _local_5) - 4)), 1);
            graphics.endFill();
        }

    }
}//package liteAssets.listOptionsItem

