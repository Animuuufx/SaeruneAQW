// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//LPFFrameSlotDisplay

package 
{
    import flash.text.TextField;
    import flash.display.MovieClip;
    import flash.display.*;
    import flash.text.*;

    public class LPFFrameSlotDisplay extends LPFFrame 
    {

        public var ti:TextField;
        private var rootClass:MovieClip;
        private var isBank:Boolean = false;

        public function LPFFrameSlotDisplay():void
        {
            x = 0;
            y = 0;
            fData = {};
        }

        override public function fOpen(_arg_1:Object):void
        {
            this.rootClass = MovieClip(stage.getChildAt(0));
            fData = _arg_1.fData;
            positionBy(_arg_1.r);
            if (("eventTypes" in _arg_1))
            {
                eventTypes = _arg_1.eventTypes;
            };
            if (("isBank" in _arg_1))
            {
                this.isBank = (((_arg_1.isBank == true) || (_arg_1.isBank == "true")) || (_arg_1.isBank == 1));
            };
            this.fDraw();
            getLayout().registerForEvents(this, eventTypes);
        }

        override public function fClose():void
        {
            fData = {};
            getLayout().unregisterFrame(this);
            if (parent != null)
            {
                parent.removeChild(this);
            };
        }

        private function fDraw():void
        {
            if (this.isBank)
            {
                this.ti.htmlText = "<font color='#FFFFFF'>";
                this.ti.htmlText = (this.ti.htmlText + fData.avatar.iBankCount);
                this.ti.htmlText = (this.ti.htmlText + "</font><font color='#CCCCCC'> / </font>");
                this.ti.htmlText = (this.ti.htmlText + "<font color='#FFFFFF'>");
                this.ti.htmlText = (this.ti.htmlText + fData.avatar.objData.iBankSlots);
                this.ti.htmlText = (this.ti.htmlText + " </font><font color='#CCCCCC'>Bank Spaces</font>");
            }
            else
            {
                this.ti.htmlText = "<font color='#FFFFFF'>";
                this.ti.htmlText = (this.ti.htmlText + (((this.rootClass.ui.mcPopup.currentLabel == "HouseInventory") || (this.rootClass.ui.mcPopup.currentLabel == "HouseBank")) ? fData.list.length : InvCat.countBag(fData.list)));
                this.ti.htmlText = (this.ti.htmlText + "</font><font color='#CCCCCC'> / </font>");
                this.ti.htmlText = (this.ti.htmlText + "<font color='#FFFFFF'>");
                this.ti.htmlText = (this.ti.htmlText + (((this.rootClass.ui.mcPopup.currentLabel == "HouseInventory") || (this.rootClass.ui.mcPopup.currentLabel == "HouseBank")) ? fData.iHouseSlots : fData.iBagSlots));
                this.ti.htmlText = (this.ti.htmlText + " </font><font color='#CCCCCC'>Backpack Spaces</font>");
            };
        }

        override public function notify(_arg_1:Object):void
        {
            this.fDraw();
        }


    }
}//package 

