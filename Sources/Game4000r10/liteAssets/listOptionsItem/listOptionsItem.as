// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.listOptionsItem.listOptionsItem

package liteAssets.listOptionsItem
{
    import flash.display.MovieClip;
    import flash.text.TextField;
    import liteAssets.mobile.VolumeButton;
    import flash.events.MouseEvent;
    import flash.events.*;
    import liteAssets.mobile.*;
    import liteAssets.handlers.*;

    public class listOptionsItem extends MovieClip 
    {

        public var txtName:TextField;
        public var txtStatus:TextField;
        public var btnLeft:MovieClip;
        public var btnRight:MovieClip;
        public var bEnabled:Boolean;
        public var sDesc:String;
        public var rootClass:MovieClip;
        private var pill:VolumeButton;
        internal var bypass:Boolean = false;

        public function listOptionsItem(_arg_1:MovieClip, _arg_2:Boolean, _arg_3:String)
        {
            this.rootClass = _arg_1;
            this.txtStatus.text = ((_arg_2) ? "ON" : " OFF");
            this.bEnabled = _arg_2;
            this.sDesc = _arg_3;
            this.btnLeft.addEventListener(MouseEvent.CLICK, this.onToggle, false, 0, true);
            this.btnRight.addEventListener(MouseEvent.CLICK, this.onToggle, false, 0, true);
            this.btnLeft.visible = (this.btnRight.visible = (this.txtStatus.visible = false));
            this.pill = new VolumeButton(72, 22, ((_arg_2) ? "ON" : "OFF"), 11);
            this.pill.dim = (!(_arg_2));
            this.pill.x = ((288 - 72) - 10);
            this.pill.y = 5;
            this.pill.addEventListener(MouseEvent.CLICK, this.onSwitch, false, 0, true);
            addChild(this.pill);
        }

        private function onSwitch(_arg_1:MouseEvent):void
        {
            this.btnLeft.dispatchEvent(new MouseEvent(MouseEvent.CLICK));
        }

        public function confirmAction(_arg_1:Object):void
        {
            if (_arg_1.accept)
            {
                this.bypass = true;
                this.btnLeft.dispatchEvent(new MouseEvent(MouseEvent.CLICK));
            };
        }

        public function onToggle(_arg_1:MouseEvent):void
        {
            var _local_2:*;
            var _local_3:*;
            switch (this.txtName.text)
            {
                case "Custom Drops UI":
                    if (((!(this.bEnabled)) || (this.bypass))) break;
                    _local_2 = new ModalMC();
                    _local_3 = {};
                    _local_3.strBody = "Turning this off will decline all drops! Are you sure?";
                    _local_3.params = {};
                    _local_3.callback = this.confirmAction;
                    _local_3.glow = "red,medium";
                    this.rootClass.ui.ModalStack.addChild(_local_2);
                    _local_2.init(_local_3);
                    return;
                case "Chat UI":
                    _local_2 = new ModalMC();
                    _local_3 = {};
                    _local_3.strBody = "You must restart your client for changes to take affect!";
                    _local_3.callback = null;
                    _local_3.btns = "mono";
                    _local_3.glow = "red,medium";
                    this.rootClass.ui.ModalStack.addChild(_local_2);
                    _local_2.init(_local_3);
                    break;
            };
            this.bypass = false;
            this.bEnabled = (!(this.bEnabled));
            this.txtStatus.text = ((this.bEnabled) ? "ON" : " OFF");
            this.pill.label = ((this.bEnabled) ? "ON" : "OFF");
            this.pill.dim = (!(this.bEnabled));
            optionHandler.cmd(this.rootClass, this.txtName.text);
        }


    }
}//package liteAssets.listOptionsItem

