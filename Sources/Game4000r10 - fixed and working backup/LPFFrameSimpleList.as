// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//LPFFrameSimpleList

package 
{
    import flash.display.MovieClip;
    import flash.text.TextField;
    import flash.display.Shape;
    import flash.display.Sprite;
    import liteAssets.mobile.TouchScroll;
    import flash.display.Stage;
    import flash.display.Graphics;
    import flash.geom.Matrix;
    import flash.events.MouseEvent;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import liteAssets.mobile.*;
    import flash.text.*;

    public class LPFFrameSimpleList extends LPFFrame 
    {

        private static const SB_W:int = 5;
        private static const PAD:int = 8;

        public var bg:MovieClip;
        public var iList:MovieClip;
        public var ti:TextField;
        private var plate:MovieClip;
        private var rootClass:MovieClip;
        private var r:Object;
        private var footMsg:String = "";
        private var listBaseY:Number = 0;
        private var bgBaseY:Number = 0;
        private var maskMC:Shape;
        private var sbTrack:Sprite;
        private var sbThumb:Sprite;
        private var touchScroll:TouchScroll;
        private var wheelStage:Stage;
        private var dragStage:Stage;
        private var scrollY:Number = 0;
        private var maxScroll:Number = 0;
        private var viewH:int = 0;
        private var thumbH:int = 0;
        private var dragOff:Number = 0;
        private var closed:Boolean = false;
        private var lastData:Object;

        public function LPFFrameSimpleList():void
        {
            x = 0;
            y = 0;
            fData = null;
        }

        override public function fOpen(_arg_1:Object):void
        {
            this.rootClass = MovieClip(stage.getChildAt(0));
            if (("fData" in _arg_1))
            {
                fData = _arg_1.fData;
            };
            this.r = _arg_1.r;
            w = int(this.r.w);
            this.listBaseY = this.iList.y;
            this.bgBaseY = this.bg.y;
            if (this.r.vCenter)
            {
                this.plate = new LPFFrameBackdrop();
                this.plate.visible = false;
                addChildAt(this.plate, 0);
            };
            this.ti.autoSize = "left";
            if (("eventTypes" in _arg_1))
            {
                eventTypes = _arg_1.eventTypes;
            };
            if ((("msg" in fData) && (fData.msg.length > 0)))
            {
                this.footMsg = fData.msg;
            };
            this.fDraw();
            positionBy(this.r);
            this.wheelStage = stage;
            if (this.wheelStage != null)
            {
                this.wheelStage.addEventListener(MouseEvent.MOUSE_WHEEL, this.onStageWheel, true, 0, true);
            };
            getLayout().registerForEvents(this, eventTypes);
        }

        override public function fClose():void
        {
            this.closed = true;
            this.clearScroll();
            if (this.wheelStage != null)
            {
                this.wheelStage.removeEventListener(MouseEvent.MOUSE_WHEEL, this.onStageWheel, true);
            };
            this.wheelStage = null;
            fData = null;
            getLayout().unregisterFrame(this);
            if (parent != null)
            {
                parent.removeChild(this);
            };
        }

        private function fDraw():void
        {
            var _local_2:Array;
            var _local_3:int;
            var _local_4:int;
            var _local_5:Array;
            var _local_6:int;
            var _local_7:Boolean;
            var _local_8:int;
            var _local_9:int;
            var _local_10:int;
            var _local_11:int;
            var _local_1:Number = (((!(fData == null)) && (fData === this.lastData)) ? this.scrollY : 0);
            this.lastData = fData;
            while (this.iList.numChildren > 0)
            {
                this.iList.removeChildAt(0);
            };
            this.clearScroll();
            if (((!(fData == null)) && (!(fData.turnin == null))))
            {
                _local_2 = ((InvCat.isToken(fData)) ? fData.turnin.concat([{
    "ItemID":int(fData.TokID),
    "sName":InvCat.tokenName(fData, this.rootClass.world),
    "iQty":int(fData.TokQty)
}]) : fData.turnin);
                _local_3 = this.capHeight();
                _local_4 = (int(this.iList.x) * 2);
                _local_5 = this.buildRows(_local_2, (int(w) - _local_4));
                _local_6 = _local_5[(_local_5.length - 1)];
                _local_7 = ((_local_3 > 0) && ((_local_6 + (this.listBaseY * 2)) > _local_3));
                if (_local_7)
                {
                    _local_5 = this.buildRows(_local_2, (((int(w) - _local_4) - SB_W) - 3));
                    _local_6 = _local_5[(_local_5.length - 1)];
                };
                _local_8 = _local_3;
                if (_local_7)
                {
                    _local_10 = _local_5[1];
                    for each (_local_11 in _local_5)
                    {
                        if ((_local_11 + (this.listBaseY * 2)) <= _local_8)
                        {
                            _local_10 = _local_11;
                        };
                    };
                    _local_8 = (_local_10 + int((this.listBaseY * 2)));
                };
                this.bg.visible = false;
                this.bg.width = int(w);
                this.bg.height = ((_local_7) ? _local_8 : (int((_local_6 + (this.listBaseY * 2))) + 1));
                _local_9 = this.centerOffset(((_local_7) ? 0 : (int(this.bg.height) + (PAD * 2))));
                this.iList.y = (this.listBaseY + _local_9);
                this.bg.y = (this.bgBaseY + _local_9);
                this.placePlate(this.bg.y, this.bg.height);
                this.ti.width = int((w - 2));
                this.ti.htmlText = this.footMsg;
                this.ti.visible = (this.ti.htmlText.length > 0);
                this.ti.y = (this.bg.height + 2);
                visible = true;
                if (_local_7)
                {
                    this.buildScroll(_local_6);
                    this.setScroll(_local_1);
                };
            }
            else
            {
                if (((!(this.r == null)) && ("emptyMsg" in this.r)))
                {
                    this.bg.visible = false;
                    this.ti.width = int((w - 2));
                    this.ti.htmlText = this.r.emptyMsg;
                    this.ti.y = (PAD + this.centerOffset((int(this.ti.height) + (PAD * 2))));
                    this.placePlate((this.ti.y - 4), (this.ti.height + 8));
                    this.ti.visible = true;
                    visible = true;
                }
                else
                {
                    visible = false;
                };
            };
        }

        private function placePlate(_arg_1:Number, _arg_2:Number):void
        {
            if (this.plate == null)
            {
                return;
            };
            this.plate.bg.width = int(w);
            this.plate.bg.height = int((_arg_2 + (PAD * 2)));
            this.plate.x = 0;
            this.plate.y = int((_arg_1 - PAD));
            this.plate.visible = true;
        }

        private function buildRows(_arg_1:Array, _arg_2:int):Array
        {
            var _local_4:int;
            var _local_5:LPFElementSimpleItem;
            while (this.iList.numChildren > 0)
            {
                this.iList.removeChildAt(0);
            };
            var _local_3:Array = [0];
            _local_4 = 0;
            var _local_6:int;
            while (_local_6 < _arg_1.length)
            {
                _local_5 = new LPFElementSimpleItem();
                _local_5.rowW = _arg_2;
                _local_5.stripe = ((_local_6 % 2) == 1);
                this.iList.addChild(_local_5);
                _local_5.fOpen({"fData":_arg_1[_local_6]});
                _local_5.x = 0;
                _local_5.y = _local_4;
                _local_4 = (_local_4 + _local_5.rowHeight);
                _local_3.push(_local_4);
                _local_6++;
            };
            return (_local_3);
        }

        private function centerOffset(_arg_1:int):int
        {
            if (((((_arg_1 <= 0) || (this.r == null)) || (!(this.r.vCenter))) || (!("maxH" in this.r))))
            {
                return (0);
            };
            var _local_2:int = this.capHeight();
            return (Math.max(0, Math.floor(((_local_2 - _arg_1) / 2))));
        }

        private function capHeight():int
        {
            return (((!(this.r == null)) && ("maxH" in this.r)) ? int(this.r.maxH) : 0);
        }

        private function buildScroll(_arg_1:int):void
        {
            this.viewH = int(this.bg.height);
            this.maxScroll = Math.max(0, ((_arg_1 + (this.listBaseY * 2)) - this.viewH));
            this.maskMC = new Shape();
            this.maskMC.graphics.beginFill(0);
            this.maskMC.graphics.drawRect(0, 0, this.bg.width, this.viewH);
            this.maskMC.graphics.endFill();
            this.maskMC.x = this.bg.x;
            this.maskMC.y = this.bg.y;
            addChild(this.maskMC);
            this.iList.mask = this.maskMC;
            this.sbTrack = new Sprite();
            this.sbTrack.x = (((this.bg.x + this.bg.width) - SB_W) - 2);
            this.sbTrack.y = (this.bg.y + 2);
            var _local_2:Graphics = this.sbTrack.graphics;
            _local_2.beginFill(0, 0.35);
            _local_2.drawRoundRect(0, 0, SB_W, (this.viewH - 4), SB_W, SB_W);
            _local_2.endFill();
            this.sbThumb = new Sprite();
            this.sbThumb.buttonMode = true;
            this.sbTrack.addChild(this.sbThumb);
            addChild(this.sbTrack);
            var _local_3:int = (this.viewH - 4);
            this.thumbH = Math.max(24, Math.min(_local_3, int(((_local_3 * this.viewH) / (_arg_1 + (this.listBaseY * 2))))));
            var _local_4:Matrix = new Matrix();
            _local_4.createGradientBox(SB_W, this.thumbH, 0, 0, 0);
            _local_2 = this.sbThumb.graphics;
            _local_2.lineStyle(1, 13145646, 1, true);
            _local_2.beginGradientFill(GradientType.LINEAR, [0x880000, 0xD80000, 0x880000], [1, 1, 1], [0, 127, 0xFF], _local_4);
            _local_2.drawRoundRect(0, 0, SB_W, this.thumbH, SB_W, SB_W);
            _local_2.endFill();
            this.sbTrack.addEventListener(MouseEvent.MOUSE_DOWN, this.onTrackDown, false, 0, true);
            this.touchScroll = TouchScroll.attach(this.iList, this.touchGetPos, this.setScroll, this.touchGetMax);
            this.setScroll(0);
        }

        private function clearScroll():void
        {
            this.endDrag();
            if (this.touchScroll != null)
            {
                this.touchScroll.detach();
                this.touchScroll = null;
            };
            if (this.sbTrack != null)
            {
                this.sbTrack.removeEventListener(MouseEvent.MOUSE_DOWN, this.onTrackDown);
                if (this.sbTrack.parent != null)
                {
                    this.sbTrack.parent.removeChild(this.sbTrack);
                };
            };
            if (((!(this.maskMC == null)) && (!(this.maskMC.parent == null))))
            {
                this.maskMC.parent.removeChild(this.maskMC);
            };
            this.iList.mask = null;
            this.sbTrack = null;
            this.sbThumb = null;
            this.maskMC = null;
            this.scrollY = 0;
            this.maxScroll = 0;
            this.iList.y = this.listBaseY;
        }

        private function setScroll(_arg_1:Number):void
        {
            this.scrollY = Math.max(0, Math.min(this.maxScroll, _arg_1));
            this.iList.y = Math.round((this.listBaseY - this.scrollY));
            if (this.sbThumb != null)
            {
                this.sbThumb.y = ((this.maxScroll > 0) ? Math.round(((((this.viewH - 4) - this.thumbH) * this.scrollY) / this.maxScroll)) : 0);
            };
        }

        private function touchGetPos():Number
        {
            return (this.scrollY);
        }

        private function touchGetMax():Number
        {
            return (this.maxScroll);
        }

        private function onStageWheel(_arg_1:MouseEvent):void
        {
            if (((((this.closed) || (this.maskMC == null)) || (!(visible))) || (stage == null)))
            {
                return;
            };
            if (!this.maskMC.hitTestPoint(_arg_1.stageX, _arg_1.stageY, true))
            {
                return;
            };
            this.setScroll((this.scrollY - (_arg_1.delta * 12)));
        }

        private function onTrackDown(_arg_1:MouseEvent):void
        {
            if (this.sbThumb == null)
            {
                return;
            };
            if (_arg_1.target == this.sbThumb)
            {
                this.dragOff = (this.sbTrack.mouseY - this.sbThumb.y);
                this.dragStage = stage;
                if (this.dragStage != null)
                {
                    this.dragStage.addEventListener(MouseEvent.MOUSE_MOVE, this.onDragMove, false, 0, true);
                    this.dragStage.addEventListener(MouseEvent.MOUSE_UP, this.onDragUp, false, 0, true);
                };
            }
            else
            {
                this.setScroll((this.scrollY + ((this.sbTrack.mouseY < this.sbThumb.y) ? -(this.viewH) : this.viewH)));
            };
        }

        private function onDragMove(_arg_1:MouseEvent):void
        {
            if (this.sbTrack == null)
            {
                return;
            };
            var _local_2:Number = ((this.viewH - 4) - this.thumbH);
            if (_local_2 <= 0)
            {
                return;
            };
            this.setScroll((((this.sbTrack.mouseY - this.dragOff) / _local_2) * this.maxScroll));
        }

        private function onDragUp(_arg_1:MouseEvent):void
        {
            this.endDrag();
        }

        private function endDrag():void
        {
            if (this.dragStage == null)
            {
                return;
            };
            this.dragStage.removeEventListener(MouseEvent.MOUSE_MOVE, this.onDragMove);
            this.dragStage.removeEventListener(MouseEvent.MOUSE_UP, this.onDragUp);
            this.dragStage = null;
        }

        override public function notify(_arg_1:Object):void
        {
            if (_arg_1.eventType == "listItemASel")
            {
                fData = null;
                if (((!(_arg_1.fData == null)) && (!(_arg_1.fData.oSel == null))))
                {
                    fData = _arg_1.fData.oSel;
                };
                this.fDraw();
                positionBy(this.r);
            };
            if (_arg_1.eventType == "refreshItems")
            {
                this.fDraw();
                positionBy(this.r);
            };
            if (_arg_1.eventType == "updateQtyValue")
            {
                this.fDraw();
                positionBy(this.r);
            };
        }


    }
}//package 

