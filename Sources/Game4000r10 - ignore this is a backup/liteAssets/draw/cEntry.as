// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.draw.cEntry

package liteAssets.draw
{
    import flash.display.MovieClip;
    import flash.text.TextField;
    import flash.events.MouseEvent;
    import flash.events.*;
    import flash.text.*;

    public class cEntry extends MovieClip 
    {

        public var entryBar:MovieClip;
        public var overEntryBar:MovieClip;
        public var txtEntry:TextField;
        private var cellName:String;
        private var sCellName:String;
        internal var rootClass:MovieClip;

        public function cEntry(_arg_1:MovieClip, _arg_2:String, _arg_3:String):void
        {
            this.rootClass = _arg_1;
            this.cellName = _arg_2;
            this.sCellName = _arg_3;
            this.gotoAndStop("idle");
            this.txtEntry.text = _arg_2;
            if (_arg_2 == this.rootClass.world.strFrame)
            {
                this.txtEntry.textColor = 12283391;
            };
            this.addEventListener(MouseEvent.ROLL_OVER, this.onHighlight, false, 0, true);
            this.addEventListener(MouseEvent.ROLL_OUT, this.onDeHighlight, false, 0, true);
            this.addEventListener(MouseEvent.CLICK, this.onClick, false, 0, true);
            this.addEventListener(MouseEvent.MOUSE_WHEEL, this.onWheel, false, 0, true);
        }

        internal function onWheel(_arg_1:MouseEvent):void
        {
            this.rootClass.cMenuUI.onScroll(_arg_1);
        }

        internal function onClick(_arg_1:MouseEvent):void
        {
            if (this.sCellName != "")
            {
                this.rootClass.world.moveToCell(this.sCellName, this.cellName);
            };
            this.rootClass.cMenuUI.reDraw(((this.sCellName != "") ? "" : this.cellName));
            this.rootClass.stage.focus = null;
        }

        internal function onHighlight(_arg_1:MouseEvent):void
        {
            this.gotoAndStop("hover");
        }

        internal function onDeHighlight(_arg_1:MouseEvent):void
        {
            this.gotoAndStop("idle");
        }


    }
}//package liteAssets.draw

