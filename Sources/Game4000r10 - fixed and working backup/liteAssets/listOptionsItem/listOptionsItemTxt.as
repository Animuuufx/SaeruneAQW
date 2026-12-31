// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.listOptionsItem.listOptionsItemTxt

package liteAssets.listOptionsItem
{
    import flash.display.MovieClip;
    import flash.text.TextField;
    import flash.display.SimpleButton;
    import flash.display.Sprite;
    import liteAssets.mobile.VolumeButton;
    import flash.display.DisplayObject;
    import flash.events.Event;
    import flash.events.MouseEvent;
    import liteAssets.draw.charPage;
    import flash.events.KeyboardEvent;
    import fl.controls.*;
    import flash.display.*;
    import flash.events.*;
    import liteAssets.mobile.*;
    import flash.text.*;
    import liteAssets.draw.*;

    public class listOptionsItemTxt extends MovieClip 
    {

        public var txtName:TextField;
        public var txtSearch:TextField;
        public var btnActive:SimpleButton;
        public var sDesc:String;
        public var rootClass:MovieClip;
        private var box:Sprite;
        private var inputX:Number = -1;

        public function listOptionsItemTxt(_arg_1:MovieClip, _arg_2:String)
        {
            var _local_4:VolumeButton;
            var _local_5:DisplayObject;
            super();
            this.rootClass = _arg_1;
            this.sDesc = _arg_2;
            this.btnActive.addEventListener(MouseEvent.CLICK, this.onActive, false, 0, true);
            this.txtSearch.addEventListener(KeyboardEvent.KEY_DOWN, this.onKeyPress, false, 0, true);
            this.btnActive.visible = false;
            var _local_3:int = 1;
            while (_local_3 < numChildren)
            {
                _local_5 = getChildAt(_local_3);
                if (((_local_5 is Shape) || ((_local_5 is MovieClip) && (!(_local_5 == this.btnActive)))))
                {
                    _local_5.visible = false;
                };
                _local_3++;
            };
            _local_4 = new VolumeButton(46, 22, "Go", 11);
            _local_4.x = ((289 - 46) - 10);
            _local_4.y = 5;
            _local_4.addEventListener(MouseEvent.CLICK, this.onGo, false, 0, true);
            addChild(_local_4);
            this.box = new Sprite();
            this.box.mouseEnabled = false;
            addChildAt(this.box, getChildIndex(this.txtSearch));
            this.txtSearch.textColor = 0xFFFFFF;
            addEventListener(Event.ADDED_TO_STAGE, this.onShown, false, 0, true);
        }

        private function onShown(_arg_1:Event):void
        {
            var _local_3:int;
            var _local_4:int;
            removeEventListener(Event.ADDED_TO_STAGE, this.onShown);
            var _local_2:TextField = (this["txtName"] as TextField);
            if (this.inputX < 0)
            {
                this.inputX = this.txtSearch.x;
            };
            _local_3 = (int(this.inputX) - 5);
            if (_local_2 != null)
            {
                _local_3 = Math.max(_local_3, (int((_local_2.x + _local_2.textWidth)) + 12));
            };
            _local_4 = ((((289 - 46) - 10) - 8) - _local_3);
            this.txtSearch.x = (_local_3 + 5);
            this.txtSearch.width = (_local_4 - 8);
            this.box.graphics.clear();
            this.box.graphics.lineStyle(1, 0x4A4A4A, 1, true);
            this.box.graphics.beginFill(789516);
            this.box.graphics.drawRoundRect(0, 0, _local_4, 22, 8, 8);
            this.box.graphics.endFill();
            this.box.x = _local_3;
            this.box.y = 5;
        }

        private function onGo(_arg_1:MouseEvent):void
        {
            this.btnActive.dispatchEvent(new MouseEvent(MouseEvent.CLICK));
        }

        public function onActive(_arg_1:MouseEvent):void
        {
            if (this.txtSearch.text.length < 1)
            {
                return;
            };
            var _local_2:charPage = new charPage(this.rootClass, this.txtSearch.text);
            this.rootClass.ui.addChild(_local_2);
        }

        public function onKeyPress(_arg_1:KeyboardEvent):void
        {
            if (_arg_1.keyCode == 13)
            {
                this.btnActive.dispatchEvent(new MouseEvent(MouseEvent.CLICK));
            };
        }


    }
}//package liteAssets.listOptionsItem

