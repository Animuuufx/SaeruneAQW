// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.listOptionsItem.listOptionsItemExtraBtn

package liteAssets.listOptionsItem
{
    import flash.display.MovieClip;
    import flash.text.TextField;
    import flash.display.SimpleButton;
    import liteAssets.mobile.VolumeButton;
    import flash.events.Event;
    import flash.events.MouseEvent;
    import fl.controls.*;
    import flash.events.*;
    import liteAssets.mobile.*;
    import flash.text.*;
    import liteAssets.handlers.*;

    public class listOptionsItemExtraBtn extends MovieClip 
    {

        public var txtName:TextField;
        public var btnActive:SimpleButton;
        public var sDesc:String;
        public var rootClass:MovieClip;
        private var pill:VolumeButton;

        public function listOptionsItemExtraBtn(_arg_1:MovieClip, _arg_2:String)
        {
            this.rootClass = _arg_1;
            this.sDesc = _arg_2;
            this.btnActive.addEventListener(MouseEvent.CLICK, this.onActive, false, 0, true);
            this.btnActive.visible = false;
            var _local_3:int;
            while (_local_3 < numChildren)
            {
                if ((getChildAt(_local_3) is StaticText))
                {
                    getChildAt(_local_3).visible = false;
                };
                _local_3++;
            };
            this.pill = new VolumeButton(60, 20, "Open", 11);
            this.pill.x = ((270 - 60) - 12);
            this.pill.y = 6;
            this.pill.addEventListener(MouseEvent.CLICK, this.onPill, false, 0, true);
            addChild(this.pill);
            addEventListener(Event.ADDED_TO_STAGE, this.onShown, false, 0, true);
        }

        private function onShown(_arg_1:Event):void
        {
            removeEventListener(Event.ADDED_TO_STAGE, this.onShown);
            if (this.txtName.text.indexOf("Reset") == 0)
            {
                this.pill.label = "Reset";
            };
        }

        private function onPill(_arg_1:MouseEvent):void
        {
            this.btnActive.dispatchEvent(new MouseEvent(MouseEvent.CLICK));
        }

        public function onActive(_arg_1:MouseEvent):void
        {
            optionHandler.cmd(this.rootClass, this.txtName.text);
        }


    }
}//package liteAssets.listOptionsItem

