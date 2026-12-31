// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.listOptionsItem.listOptionsItemBtn

package liteAssets.listOptionsItem
{
    import flash.display.MovieClip;
    import flash.text.TextField;
    import flash.display.SimpleButton;
    import liteAssets.mobile.VolumeButton;
    import flash.events.Event;
    import flash.events.MouseEvent;
    import flash.events.*;
    import liteAssets.mobile.*;
    import flash.text.*;
    import liteAssets.handlers.*;

    public class listOptionsItemBtn extends MovieClip 
    {

        private static const PILL_W:int = 72;
        private static const ACTION_LABELS:Object = {
            "Decline All Drops":"Decline",
            "Reset UI Positions":"Reset"
        };

        public var txtName:TextField;
        public var btnActive:SimpleButton;
        public var sDesc:String;
        public var rootClass:MovieClip;
        private var pill:VolumeButton;
        internal var bypass:Boolean = false;

        public function listOptionsItemBtn(_arg_1:MovieClip, _arg_2:String)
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
            this.pill = new VolumeButton(PILL_W, 22, "Open", 11);
            this.pill.x = ((288 - PILL_W) - 10);
            this.pill.y = 5;
            this.pill.addEventListener(MouseEvent.CLICK, this.onPill, false, 0, true);
            addChild(this.pill);
            addEventListener(Event.ADDED_TO_STAGE, this.onShown, false, 0, true);
        }

        private function onShown(_arg_1:Event):void
        {
            removeEventListener(Event.ADDED_TO_STAGE, this.onShown);
            this.relabel();
        }

        private function onPill(_arg_1:MouseEvent):void
        {
            this.btnActive.dispatchEvent(new MouseEvent(MouseEvent.CLICK));
            this.relabel();
        }

        private function relabel():void
        {
            var _local_1:String = this.txtName.text;
            var _local_2:int = _local_1.indexOf(": ");
            if (_local_2 > 0)
            {
                this.txtName.text = _local_1.substr(0, _local_2);
                this.pill.label = _local_1.substr((_local_2 + 2));
            }
            else
            {
                this.pill.label = ((ACTION_LABELS[_local_1] != null) ? ACTION_LABELS[_local_1] : "Open");
            };
        }

        public function confirmAction(_arg_1:Object):void
        {
            if (_arg_1.accept)
            {
                this.bypass = true;
                this.btnActive.dispatchEvent(new MouseEvent(MouseEvent.CLICK));
            };
        }

        public function onActive(_arg_1:MouseEvent):void
        {
            var _local_2:*;
            var _local_3:*;
            switch (this.txtName.text)
            {
                case "Decline All Drops":
                    if (this.bypass) break;
                    _local_2 = new ModalMC();
                    _local_3 = {};
                    _local_3.strBody = "Are you sure you want to decline all drops?";
                    _local_3.params = {};
                    _local_3.callback = this.confirmAction;
                    _local_3.glow = "red,medium";
                    this.rootClass.ui.ModalStack.addChild(_local_2);
                    _local_2.init(_local_3);
                    return;
            };
            if (this.txtName.text.indexOf("Mobile Controls") == 0)
            {
                this.txtName.text = VolumePanel.cycleTouch();
                this.rootClass.ui.ToolTip.close();
                return;
            };
            if (this.txtName.text.indexOf("Mobile UI Size") == 0)
            {
                this.txtName.text = Mobile.cycleSize();
                this.rootClass.ui.ToolTip.close();
                return;
            };
            if (this.txtName.text.indexOf("Crowd Mode") == 0)
            {
                this.txtName.text = this.rootClass.cycleCrowd();
                this.rootClass.ui.ToolTip.close();
                return;
            };
            if (this.txtName.text.indexOf("Max FPS") == 0)
            {
                this.txtName.text = this.rootClass.cycleMaxFPS();
                this.rootClass.ui.ToolTip.close();
                return;
            };
            this.bypass = false;
            optionHandler.cmd(this.rootClass, this.txtName.text);
        }


    }
}//package liteAssets.listOptionsItem

