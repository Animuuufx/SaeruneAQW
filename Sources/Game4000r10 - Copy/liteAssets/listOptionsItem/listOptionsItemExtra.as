// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.listOptionsItem.listOptionsItemExtra

package liteAssets.listOptionsItem
{
    import flash.display.MovieClip;
    import flash.text.TextField;
    import flash.events.MouseEvent;
    import fl.controls.*;
    import flash.events.*;
    import flash.text.*;
    import liteAssets.handlers.*;

    public class listOptionsItemExtra extends MovieClip 
    {

        public var txtName:TextField;
        public var chkActive:MovieClip;
        public var sDesc:String;
        public var rootClass:MovieClip;
        internal var bypass:Boolean = false;

        public function listOptionsItemExtra(_arg_1:MovieClip, _arg_2:Boolean, _arg_3:String)
        {
            this.rootClass = _arg_1;
            this.sDesc = _arg_3;
            this.chkActive.checkmark.visible = _arg_2;
            this.chkActive.addEventListener(MouseEvent.CLICK, this.onToggle, false, 0, true);
        }

        public function confirmAction(_arg_1:Object):void
        {
            if (_arg_1.accept)
            {
                this.bypass = true;
                this.chkActive.dispatchEvent(new MouseEvent(MouseEvent.CLICK));
            };
        }

        public function onToggle(_arg_1:MouseEvent):void
        {
            var _local_2:Class;
            var _local_3:*;
            var _local_4:*;
            switch (this.txtName.text)
            {
                case "Quantity Warnings":
                    if (((!(this.chkActive.checkmark.visible)) || (this.bypass))) break;
                    _local_3 = new ModalMC();
                    _local_4 = {};
                    _local_4.strBody = "Turning this off means that you will not go to player support for unaccepted drops! Are you sure?";
                    _local_4.params = {};
                    _local_4.callback = this.confirmAction;
                    _local_4.glow = "red,medium";
                    this.rootClass.ui.ModalStack.addChild(_local_3);
                    _local_3.init(_local_4);
                    return;
            };
            this.bypass = false;
            this.chkActive.checkmark.visible = (!(this.chkActive.checkmark.visible));
            optionHandler.cmd(this.rootClass, this.txtName.text);
        }


    }
}//package liteAssets.listOptionsItem

