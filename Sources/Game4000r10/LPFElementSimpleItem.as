// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//LPFElementSimpleItem

package 
{
    import flash.display.MovieClip;
    import flash.text.TextField;
    import flash.display.Shape;
    import flash.events.MouseEvent;
    import flash.display.Graphics;
    import flash.display.*;
    import flash.events.*;
    import flash.text.*;

    public class LPFElementSimpleItem extends MovieClip 
    {

        public static const ROW_H:int = 26;
        public static const ROW_H2:int = 40;
        public static const TWO_LINE_W:int = 200;
        private static const PAD_L:int = 18;

        public var tName:TextField;
        public var tQty:TextField;
        private var rootClass:MovieClip;
        protected var eventType:String = "";
        protected var sMode:String;
        public var fData:Object = {};
        public var fParent:LPFFrame;
        public var rowW:int = 240;
        public var stripe:Boolean = false;
        private var rowH:int = 26;
        private var plate:Shape;
        private var badge:Shape;
        private var hovered:Boolean = false;
        private var pct:Number = 0;
        private var full:Boolean = false;

        public function LPFElementSimpleItem():void
        {
            this.plate = new Shape();
            addChildAt(this.plate, 0);
            this.badge = new Shape();
            addChild(this.badge);
            mouseChildren = false;
            addEventListener(MouseEvent.ROLL_OVER, this.onRoll, false, 0, true);
            addEventListener(MouseEvent.ROLL_OUT, this.onRoll, false, 0, true);
        }

        public function get rowHeight():int
        {
            return (this.rowH);
        }

        private function get twoLine():Boolean
        {
            return (this.rowW < TWO_LINE_W);
        }

        protected function update():void
        {
        }

        public function fOpen(_arg_1:Object):void
        {
            this.fData = _arg_1.fData;
            if (("eventType" in _arg_1))
            {
                this.eventType = _arg_1.eventType;
            };
            this.rootClass = MovieClip(stage.getChildAt(0));
            this.fDraw();
        }

        public function fClose():void
        {
            this.fData = null;
            removeEventListener(MouseEvent.ROLL_OVER, this.onRoll);
            removeEventListener(MouseEvent.ROLL_OUT, this.onRoll);
            parent.removeChild(this);
        }

        private function onRoll(_arg_1:MouseEvent):void
        {
            this.hovered = (_arg_1.type == MouseEvent.ROLL_OVER);
            this.drawPlate();
        }

        private function get realQty():int
        {
            var _local_1:Number = this.fData.iQty;
            var _local_2:* = MovieClip(MovieClip(MovieClip(MovieClip(parent).parent).parent).parent);
            if (_local_2.iQty > 1)
            {
                _local_1 = (this.fData.iQty * Math.floor((_local_2.iQty / _local_2.iSel.iQty)));
            };
            return (_local_1);
        }

        protected function fDraw():void
        {
            var _local_7:String;
            var _local_1:* = "#7CFC00";
            var _local_2:* = "#FF4444";
            var _local_3:* = "#999999";
            var _local_4:Object = this.rootClass.world.invTree[this.fData.ItemID];
            var _local_5:int;
            var _local_6:Boolean;
            if (_local_4 != null)
            {
                _local_5 = _local_4.iQty;
            };
            if (_local_5 >= this.realQty)
            {
                _local_6 = true;
            };
            if (_local_6)
            {
                _local_7 = (((((("<font color='" + _local_1) + "'>") + _local_5) + "/") + this.realQty) + "</font>");
            }
            else
            {
                _local_7 = (((((("<font color='" + _local_2) + "'>") + _local_5) + "/") + this.realQty) + "</font>");
                if (((!(this.rootClass.world.bankinfo == null)) && (this.rootClass.world.bankinfo.isItemInBank(this.fData.ItemID))))
                {
                    _local_7 = (_local_7 + (((("<font color='" + _local_3) + "'> (+") + this.rootClass.world.bankinfo.getBankItem(this.fData.ItemID).iQty) + " in bank)</font>"));
                };
            };
            this.tQty.wordWrap = false;
            this.tQty.autoSize = TextFieldAutoSize.LEFT;
            this.tQty.htmlText = _local_7;
            this.tName.autoSize = TextFieldAutoSize.LEFT;
            this.tName.wordWrap = true;
            this.tName.x = PAD_L;
            if (this.twoLine)
            {
                this.tName.width = ((this.rowW - 6) - PAD_L);
                this.tName.htmlText = String(this.fData.sName);
                this.tName.y = 3;
                this.tQty.x = PAD_L;
                this.tQty.y = ((this.tName.y + this.tName.height) - 3);
                this.rowH = Math.max(ROW_H2, int(((this.tQty.y + this.tQty.height) + 4)));
            }
            else
            {
                this.tQty.x = ((this.rowW - 6) - this.tQty.width);
                this.tName.width = ((this.tQty.x - 6) - PAD_L);
                this.tName.htmlText = String(this.fData.sName);
                this.rowH = Math.max(ROW_H, int((this.tName.height + 8)));
                this.tQty.y = Math.round((((ROW_H - 2) - this.tQty.height) / 2));
                this.tName.y = Math.round((((this.rowH - 2) - this.tName.height) / 2));
            };
            this.pct = ((this.realQty > 0) ? Math.min(1, (_local_5 / this.realQty)) : 1);
            this.full = _local_6;
            this.drawPlate();
            this.drawBadge();
        }

        private function drawPlate():void
        {
            var _local_1:Graphics = this.plate.graphics;
            _local_1.clear();
            var _local_2:int = this.rowH;
            _local_1.beginFill(((this.stripe) ? 0x232323 : 0x1C1C1C));
            _local_1.drawRect(0, 0, this.rowW, _local_2);
            _local_1.endFill();
            if (this.hovered)
            {
                _local_1.beginFill(4862488, 0.45);
                _local_1.drawRect(0, 0, this.rowW, _local_2);
                _local_1.endFill();
                _local_1.lineStyle(1, 13145646, 1, true);
                _local_1.drawRect(0.5, 0.5, (this.rowW - 1), (_local_2 - 1));
                _local_1.lineStyle();
            };
            var _local_3:int = ((this.rowW - PAD_L) - 6);
            _local_1.beginFill(0x2E2E2E);
            _local_1.drawRect(PAD_L, (_local_2 - 4), _local_3, 2);
            _local_1.endFill();
            var _local_4:int = Math.round((_local_3 * this.pct));
            if (_local_4 > 0)
            {
                _local_1.beginFill(((this.full) ? 0x41A600 : 13145646));
                _local_1.drawRect(PAD_L, (_local_2 - 4), _local_4, 2);
                _local_1.endFill();
            };
        }

        private function drawBadge():void
        {
            var _local_1:Graphics = this.badge.graphics;
            _local_1.clear();
            this.badge.x = 9;
            this.badge.y = Math.round((this.tName.y + (Math.min(this.tName.height, 18) / 2)));
            if (!this.full)
            {
                _local_1.lineStyle(1.5, 0x555555, 1, true);
                _local_1.drawCircle(0, 0, 4.5);
                return;
            };
            _local_1.beginFill(0x41A600);
            _local_1.drawCircle(0, 0, 6);
            _local_1.endFill();
            _local_1.lineStyle(1.8, 0xFFFFFF, 1, true);
            _local_1.moveTo(-2.8, 0.2);
            _local_1.lineTo(-0.8, 2.3);
            _local_1.lineTo(3, -2.4);
        }

        public function subscribeTo(_arg_1:LPFFrame):void
        {
            this.fParent = _arg_1;
        }

        public function select():void
        {
        }

        public function deselect():void
        {
        }

        protected function onClick(_arg_1:MouseEvent):void
        {
        }

        protected function onMouseOver(_arg_1:MouseEvent):void
        {
        }

        protected function onMouseOut(_arg_1:MouseEvent):void
        {
        }


    }
}//package 

