// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.mobile.DropPopover

package liteAssets.mobile
{
    import flash.display.Sprite;
    import flash.filters.GlowFilter;
    import flash.filters.DropShadowFilter;
    import flash.display.MovieClip;
    import flash.display.Shape;
    import flash.display.DisplayObject;
    import flash.geom.Rectangle;
    import flash.text.TextField;
    import flash.text.TextFormat;
    import flash.display.Graphics;
    import flash.events.Event;
    import flash.events.MouseEvent;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import flash.text.*;
    import liteAssets.draw.*;
    import flash.utils.*;
    import flash.filters.*;

    public class DropPopover extends Sprite 
    {

        public static const ACCEPT:String = "accept";
        public static const DECLINE:String = "decline";
        public static const PREVIEW:String = "preview";
        public static const BLOCK:String = "block";
        private static const STAGE_W:int = 960;
        private static const PAD:int = 12;
        private static const GAP:int = 8;
        private static const TEXT_GAP:int = 10;
        private static const EDGE:int = 4;
        private static const RADIUS:int = 16;
        private static const OPEN_MS:int = 120;
        private static const FILL:uint = 723723;
        private static const RIM:uint = 0x3A3A3A;
        private static const ELL:String = String.fromCharCode(8230);
        private static const AC_GAP:int = 5;
        private static const BLOCK_CAP:int = 11;
        private static const BLOCK_OUTLINE:GlowFilter = new GlowFilter(0, 1, 3, 3, 8, 2);
        private static const LIFT:DropShadowFilter = new DropShadowFilter(3, 90, 0, 0.6, 10, 10, 1, 2);

        public var key:String;
        public var item:Object;
        private var g:MovieClip;
        private var cb:Function;
        private var pw:int;
        private var ph:int;
        private var bw:int;
        private var bh:int;
        private var iconW:int;
        private var iconH:int;
        private var textX:int;
        private var textW:int;
        private var qty:int = -1;
        private var pivot:Sprite;
        private var win:Sprite;
        private var back:Shape;
        private var iconBox:Sprite;
        private var check:Sprite;
        private var acIcon:DisplayObject;
        private var acW:int = 0;
        private var icR:Rectangle = new Rectangle();
        private var nameTf:TextField;
        private var nameFmt:TextFormat = new TextFormat();
        private var qtyFmt:TextFormat = new TextFormat(null, null, 0xFFFFFF);
        private var acceptBtn:VolumeButton;
        private var declineBtn:VolumeButton;
        private var previewBtn:VolumeButton;
        private var blockBtn:VolumeButton;
        private var blockGlyph:Shape;
        private var blockCap:TextField;
        private var blockW:int;
        private var openAt:int = 0;

        public function DropPopover(_arg_1:MovieClip, _arg_2:Function)
        {
            this.g = _arg_1;
            this.cb = _arg_2;
            tabEnabled = false;
            tabChildren = false;
            this.bh = Mobile.touchPx(8);
            this.bw = Math.max(88, Math.round((this.bh * 1.5)));
            var _local_3:int = Math.max(46, Mobile.touchPx(8));
            var _local_4:Number = Math.min((_local_3 / DropSlot.REF_W), (DropSlot.slotH(_local_3) / DropSlot.REF_H));
            this.iconW = Math.round((DropSlot.ICON_W * _local_4));
            this.iconH = Math.round((DropSlot.ICON_H * _local_4));
            this.pw = (((PAD * 2) + (this.bw * 3)) + (GAP * 2));
            this.textX = ((PAD + this.iconW) + TEXT_GAP);
            this.blockW = Math.max(36, Mobile.touchPx(7));
            this.textW = (((((this.pw - PAD) - this.textX) - 6) - this.blockW) - GAP);
            this.pivot = new Sprite();
            this.win = new Sprite();
            this.pivot.addChild(this.win);
            addChild(this.pivot);
            this.back = new Shape();
            this.back.filters = [LIFT];
            this.win.addChild(this.back);
            this.iconBox = new Sprite();
            this.iconBox.mouseEnabled = false;
            this.iconBox.mouseChildren = false;
            this.iconBox.x = PAD;
            this.win.addChild(this.iconBox);
            this.check = DropSlot.checkMark(Math.round((this.iconH * 0.5)));
            this.check.visible = false;
            this.nameTf = MailArt.tf(15, 0xFFFFFF, true);
            this.nameTf.x = (this.textX - 2);
            this.win.addChild(this.nameTf);
            this.win.addChild(this.check);
            this.nameTf.text = "Wg";
            this.acIcon = makeAC(Math.round(((this.nameTf.height - 4) * 0.8)));
            this.nameTf.text = "";
            if (this.acIcon != null)
            {
                this.acIcon.visible = false;
                this.acIcon.x = this.textX;
                this.win.addChild(this.acIcon);
            };
            this.acceptBtn = this.button("Accept", 0, this.onAccept);
            this.declineBtn = this.button("Decline", 1, this.onDecline);
            this.previewBtn = this.button("Preview", 2, this.onPreview);
            this.blockBtn = new VolumeButton(this.blockW, this.blockW, "", 13);
            this.blockBtn.x = ((this.pw - PAD) - this.blockW);
            this.blockBtn.addEventListener(MouseEvent.CLICK, this.onBlock, false, 0, true);
            this.win.addChild(this.blockBtn);
            this.blockGlyph = new Shape();
            this.blockGlyph.filters = [BLOCK_OUTLINE];
            var _local_5:Graphics = this.blockGlyph.graphics;
            var _local_6:Number = (this.blockW * 0.27);
            var _local_7:Number = (_local_6 * 0.7071);
            _local_5.lineStyle(Math.max(2.5, (this.blockW * 0.07)), 0xFFFFFF, 1, true, LineScaleMode.NORMAL, CapsStyle.ROUND);
            _local_5.drawCircle(0, 0, _local_6);
            _local_5.moveTo(-(_local_7), _local_7);
            _local_5.lineTo(_local_7, -(_local_7));
            this.blockGlyph.x = (this.blockGlyph.y = Math.round((this.blockW / 2)));
            this.blockBtn.addChild(this.blockGlyph);
            this.blockCap = MailArt.tf(BLOCK_CAP, 0xFFFFFF, true);
            this.blockCap.filters = [BLOCK_OUTLINE];
            this.blockCap.text = "Block";
            this.blockCap.x = Math.round((this.blockBtn.x + ((this.blockW - this.blockCap.width) / 2)));
            this.win.addChild(this.blockCap);
        }

        private static function makeAC(_arg_1:Number):DisplayObject
        {
            var _local_2:Class;
            var _local_3:DisplayObject;
            var _local_4:Rectangle;
            var _local_5:Sprite;
            try
            {
                _local_2 = (getDefinitionByName("LPFIconCoins") as Class);
                _local_3 = (new (_local_2)() as DisplayObject);
                _local_4 = _local_3.getBounds(_local_3);
                if (_local_4.height <= 0)
                {
                    return (null);
                };
                _local_3.scaleX = (_local_3.scaleY = (_arg_1 / _local_4.height));
                _local_5 = new Sprite();
                _local_5.mouseEnabled = false;
                _local_5.mouseChildren = false;
                _local_3.x = (-(_local_4.x) * _local_3.scaleX);
                _local_3.y = (-(_local_4.y) * _local_3.scaleY);
                _local_5.addChild(_local_3);
                return (_local_5);
            }
            catch(e:Error)
            {
            };
            return (null);
        }


        public function get boxW():int
        {
            return (this.pw);
        }

        public function get boxH():int
        {
            return (this.ph);
        }

        public function open(_arg_1:Object, _arg_2:int, _arg_3:String, _arg_4:Boolean=false):void
        {
            this.item = _arg_1;
            this.key = _arg_3;
            this.busy = false;
            this.setIcon(_arg_1);
            this.check.visible = _arg_4;
            var _local_5:Boolean = (((!(this.acIcon == null)) && (!(_arg_1 == null))) && (int(_arg_1.bCoins) == 1));
            if (this.acIcon != null)
            {
                this.acIcon.visible = _local_5;
            };
            this.acW = ((_local_5) ? (Math.round(this.acIcon.width) + AC_GAP) : 0);
            this.nameTf.x = ((this.textX - 2) + this.acW);
            this.qty = _arg_2;
            this.setTitle();
            this.layout();
            this.startAnim();
        }

        public function setQty(_arg_1:int):void
        {
            if (_arg_1 == this.qty)
            {
                return;
            };
            this.qty = _arg_1;
            this.setTitle();
        }

        public function set busy(_arg_1:Boolean):void
        {
            this.acceptBtn.mouseEnabled = (!(_arg_1));
            this.acceptBtn.alpha = ((_arg_1) ? 0.5 : 1);
        }

        public function place(_arg_1:Number, _arg_2:Number, _arg_3:Array):void
        {
            var _local_7:Rectangle;
            var _local_4:Number = Math.round((_arg_1 - (this.pw / 2)));
            var _local_5:Number = Math.round((_arg_2 - this.ph));
            _local_4 = Math.max(EDGE, Math.min(((STAGE_W - EDGE) - this.pw), _local_4));
            if (_local_5 < EDGE)
            {
                _local_5 = EDGE;
            };
            var _local_6:int;
            while (((!(_arg_3 == null)) && (_local_6 < _arg_3.length)))
            {
                _local_7 = _arg_3[_local_6];
                if (!((((_local_7.bottom <= _local_5) || (_local_7.top >= (_local_5 + this.ph))) || (_local_7.right <= _local_4)) || (_local_7.left >= (_local_4 + this.pw))))
                {
                    if ((_local_7.x + (_local_7.width / 2)) > _arg_1)
                    {
                        _local_4 = Math.min(_local_4, ((_local_7.left - GAP) - this.pw));
                    }
                    else
                    {
                        _local_4 = Math.max(_local_4, (_local_7.right + GAP));
                    };
                };
                _local_6++;
            };
            this.x = Math.max(EDGE, Math.min(((STAGE_W - EDGE) - this.pw), _local_4));
            this.y = _local_5;
        }

        public function destroy():void
        {
            removeEventListener(Event.ENTER_FRAME, this.onAnim);
            this.acceptBtn.removeEventListener(MouseEvent.CLICK, this.onAccept);
            this.declineBtn.removeEventListener(MouseEvent.CLICK, this.onDecline);
            this.previewBtn.removeEventListener(MouseEvent.CLICK, this.onPreview);
            this.blockBtn.removeEventListener(MouseEvent.CLICK, this.onBlock);
            while (this.iconBox.numChildren > 0)
            {
                this.iconBox.removeChildAt(0);
            };
            if (parent != null)
            {
                parent.removeChild(this);
            };
            this.cb = null;
            this.g = null;
            this.item = null;
        }

        private function button(_arg_1:String, _arg_2:int, _arg_3:Function):VolumeButton
        {
            var _local_4:VolumeButton = new VolumeButton(this.bw, this.bh, _arg_1, 13);
            _local_4.x = (PAD + (_arg_2 * (this.bw + GAP)));
            _local_4.addEventListener(MouseEvent.CLICK, _arg_3, false, 0, true);
            this.win.addChild(_local_4);
            return (_local_4);
        }

        private function setIcon(_arg_1:Object):void
        {
            while (this.iconBox.numChildren > 0)
            {
                this.iconBox.removeChildAt(0);
            };
            this.icR.setTo(0, 0, this.iconW, this.iconH);
            var _local_2:DisplayObject = DropSlot.icon(this.g, _arg_1);
            if (_local_2 == null)
            {
                return;
            };
            var _local_3:Rectangle = _local_2.getBounds(_local_2);
            if (((_local_3.width > 0) && (_local_3.height > 0)))
            {
                _local_2.scaleX = (_local_2.scaleY = Math.min((this.iconW / _local_3.width), (this.iconH / _local_3.height)));
            };
            _local_2.x = Math.round((((this.iconW - (_local_3.width * _local_2.scaleX)) / 2) - (_local_3.x * _local_2.scaleX)));
            _local_2.y = Math.round((((this.iconH - (_local_3.height * _local_2.scaleY)) / 2) - (_local_3.y * _local_2.scaleY)));
            this.iconBox.addChild(_local_2);
            this.icR = _local_2.getBounds(this.iconBox);
        }

        private function setTitle():void
        {
            var _local_3:int;
            var _local_4:int;
            var _local_5:String;
            var _local_6:int;
            var _local_7:String;
            var _local_1:String = (((!(this.item == null)) && (!(this.item.sName == null))) ? String(this.item.sName) : "");
            var _local_2:String = (" x" + this.qty);
            this.nameTf.text = (_local_1 + _local_2);
            if (this.nameTf.textWidth > (this.textW - this.acW))
            {
                _local_3 = 0;
                _local_4 = (_local_1.length - 1);
                _local_5 = ELL;
                while (_local_3 <= _local_4)
                {
                    _local_6 = ((_local_3 + _local_4) >> 1);
                    _local_7 = (_local_1.substr(0, _local_6).replace(/\s+$/, "") + ELL);
                    this.nameTf.text = (_local_7 + _local_2);
                    if (this.nameTf.textWidth <= (this.textW - this.acW))
                    {
                        _local_5 = _local_7;
                        _local_3 = (_local_6 + 1);
                    }
                    else
                    {
                        _local_4 = (_local_6 - 1);
                    };
                };
                _local_1 = _local_5;
                this.nameTf.text = (_local_1 + _local_2);
            };
            this.nameFmt.color = DropSlot.nameColor(this.item);
            if (_local_1.length > 0)
            {
                this.nameTf.setTextFormat(this.nameFmt, 0, _local_1.length);
            };
            this.nameTf.setTextFormat(this.qtyFmt, _local_1.length, this.nameTf.length);
        }

        private function layout():void
        {
            var _local_7:VolumeButton;
            var _local_1:Number = (this.nameTf.height - 4);
            var _local_2:int = Math.max(this.iconH, Math.ceil(_local_1), ((this.blockW + Math.ceil(this.blockCap.height)) - 6));
            this.iconBox.y = (PAD + Math.round(((_local_2 - this.iconH) / 2)));
            this.nameTf.y = ((PAD - 2) + Math.round(((_local_2 - _local_1) / 2)));
            if (this.acIcon != null)
            {
                this.acIcon.y = Math.round(((this.nameTf.y + 2) + ((_local_1 - this.acIcon.height) / 2)));
            };
            this.check.x = Math.round(((this.iconBox.x + this.icR.right) + (this.iconH * 0.15)));
            this.check.y = Math.round(((this.iconBox.y + this.icR.top) - (this.iconH * 0.08)));
            this.blockBtn.y = (PAD - 2);
            this.blockCap.y = ((this.blockBtn.y + this.blockW) - 4);
            var _local_3:int = ((PAD + _local_2) + PAD);
            this.ph = ((_local_3 + this.bh) + PAD);
            var _local_4:Array = [this.acceptBtn, this.declineBtn, this.previewBtn];
            var _local_5:int;
            while (_local_5 < _local_4.length)
            {
                _local_7 = _local_4[_local_5];
                _local_7.y = _local_3;
                TouchTargets.pad(_local_7, 0, 0, new Rectangle((_local_7.x - (GAP / 2)), (_local_3 - (GAP / 2)), (this.bw + GAP), ((this.bh + (GAP / 2)) + PAD)));
                _local_5++;
            };
            var _local_6:Graphics = this.back.graphics;
            _local_6.clear();
            _local_6.lineStyle(1, RIM, 1, true);
            _local_6.beginFill(FILL, 0.96);
            _local_6.drawRoundRect(0, 0, this.pw, this.ph, RADIUS, RADIUS);
            _local_6.endFill();
            this.win.x = (-(this.pw) / 2);
            this.win.y = -(this.ph);
            this.pivot.x = (this.pw / 2);
            this.pivot.y = this.ph;
        }

        private function startAnim():void
        {
            this.openAt = getTimer();
            this.pivot.alpha = 0;
            this.pivot.scaleX = (this.pivot.scaleY = 0.94);
            addEventListener(Event.ENTER_FRAME, this.onAnim, false, 0, true);
        }

        private function onAnim(_arg_1:Event):void
        {
            var _local_2:Number = Math.min(1, ((getTimer() - this.openAt) / OPEN_MS));
            var _local_3:Number = (1 - ((1 - _local_2) * (1 - _local_2)));
            this.pivot.alpha = _local_3;
            this.pivot.scaleX = (this.pivot.scaleY = (0.94 + (0.06 * _local_3)));
            if (_local_2 < 1)
            {
                return;
            };
            removeEventListener(Event.ENTER_FRAME, this.onAnim);
        }

        private function fire(_arg_1:String):void
        {
            if (this.cb != null)
            {
                this.cb(_arg_1);
            };
        }

        private function onAccept(_arg_1:MouseEvent):void
        {
            this.fire(ACCEPT);
        }

        private function onDecline(_arg_1:MouseEvent):void
        {
            this.fire(DECLINE);
        }

        private function onPreview(_arg_1:MouseEvent):void
        {
            this.fire(PREVIEW);
        }

        private function onBlock(_arg_1:MouseEvent):void
        {
            this.fire(BLOCK);
        }


    }
}//package liteAssets.mobile

