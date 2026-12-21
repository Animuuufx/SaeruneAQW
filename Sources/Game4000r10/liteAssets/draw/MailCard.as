// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.draw.MailCard

package liteAssets.draw
{
    import flash.display.Sprite;
    import flash.display.MovieClip;
    import flash.display.DisplayObject;
    import flash.text.TextField;
    import flash.display.Shape;
    import flash.display.Graphics;
    import flash.geom.Matrix;
    import flash.geom.Rectangle;
    import flash.events.MouseEvent;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import flash.filters.*;

    public class MailCard extends Sprite 
    {

        private static const POP_MS:Number = 260;
        private static const SHIMMER_MS:Number = 700;
        private static const SHIMMER_CYCLE:Number = 3500;
        private static const GREY_MATRIX:Array = [0.3, 0.59, 0.11, 0, 0, 0.3, 0.59, 0.11, 0, 0, 0.3, 0.59, 0.11, 0, 0, 0, 0, 0, 1, 0];

        private var rootClass:MovieClip;
        private var att:Object;
        private var index:int;
        private var content:Sprite;
        private var slot:Sprite;
        private var iconHolder:Sprite;
        private var iconD:DisplayObject;
        private var acMarkTf:TextField;
        private var qtyTf:TextField;
        private var labelTf:TextField;
        private var checkHolder:Sprite;
        private var shimmerBand:Shape;
        private var shimmerMask:Shape;
        private var shimmerEnabled:Boolean;
        private var visualClaimed:Boolean;
        private var hoverOpen:Boolean = false;
        private var popPending:Boolean = false;
        private var popDelay:int = 0;
        private var popAt:int = -1;
        private var popPlaying:Boolean = false;
        private var popStart:int = 0;

        public function MailCard(_arg_1:MovieClip, _arg_2:Object, _arg_3:int)
        {
            this.rootClass = _arg_1;
            this.att = ((_arg_2 != null) ? _arg_2 : {});
            this.index = _arg_3;
            this.shimmerEnabled = (!(this.att.ok == 1));
            this.visualClaimed = (this.att.ok == 1);
            mouseChildren = false;
            this.content = new Sprite();
            addChild(this.content);
            this.slot = new Sprite();
            this.content.addChild(this.slot);
            this.iconHolder = new Sprite();
            this.iconHolder.mouseEnabled = false;
            this.iconHolder.mouseChildren = false;
            this.content.addChild(this.iconHolder);
            if (this.shimmerEnabled)
            {
                this.buildShimmer();
            };
            this.checkHolder = new Sprite();
            this.checkHolder.mouseEnabled = false;
            this.checkHolder.mouseChildren = false;
            this.content.addChild(this.checkHolder);
            this.acMarkTf = MailArt.tf(9, MailArt.GOLD, true, true);
            this.content.addChild(this.acMarkTf);
            this.qtyTf = MailArt.tf(12, 0xFFFFFF, true);
            this.qtyTf.filters = [new GlowFilter(0, 1, 3, 3, 4)];
            this.content.addChild(this.qtyTf);
            this.labelTf = MailArt.tf(10, 15260864);
            this.content.addChild(this.labelTf);
            this.drawSlot(false);
            this.drawIcon();
            this.drawAcMark();
            this.drawQty();
            this.drawLabel();
            this.drawClaimState();
            addEventListener(MouseEvent.ROLL_OVER, this.onRollOver, false, 0, true);
            addEventListener(MouseEvent.ROLL_OUT, this.onRollOut, false, 0, true);
        }

        public function tick(_arg_1:int):void
        {
            var _local_2:Number;
            var _local_3:Boolean;
            var _local_4:Number;
            try
            {
                if (this.popPending)
                {
                    if (this.popAt < 0)
                    {
                        this.popAt = (_arg_1 + this.popDelay);
                    };
                    if (_arg_1 >= this.popAt)
                    {
                        this.popPending = false;
                        this.popPlaying = true;
                        this.popStart = _arg_1;
                    };
                };
                if (this.popPlaying)
                {
                    _local_2 = ((_arg_1 - this.popStart) / POP_MS);
                    _local_3 = false;
                    if (_local_2 >= 1)
                    {
                        _local_2 = 1;
                        _local_3 = true;
                    };
                    _local_4 = (1 + (0.15 * (1 - Math.abs(((2 * _local_2) - 1)))));
                    this.content.scaleX = (this.content.scaleY = _local_4);
                    this.content.x = ((64 - (64 * _local_4)) / 2);
                    this.content.y = ((74 - (74 * _local_4)) / 2);
                    if (_local_3)
                    {
                        this.popPlaying = false;
                        this.content.scaleX = (this.content.scaleY = 1);
                        this.content.x = 0;
                        this.content.y = 0;
                        this.visualClaimed = true;
                        this.drawClaimState();
                    };
                };
                if ((((this.shimmerEnabled) && (!(this.visualClaimed))) && (!(this.shimmerBand == null))))
                {
                    this.tickShimmer(_arg_1);
                };
            }
            catch(e:Error)
            {
            };
        }

        public function pop(_arg_1:int):void
        {
            this.popPending = true;
            this.popPlaying = false;
            this.popAt = -1;
            this.popDelay = _arg_1;
        }

        public function destroy():void
        {
            removeEventListener(MouseEvent.ROLL_OVER, this.onRollOver);
            removeEventListener(MouseEvent.ROLL_OUT, this.onRollOut);
            try
            {
                if (((this.hoverOpen) && (!(this.rootClass == null))))
                {
                    this.rootClass.ui.ToolTip.close();
                };
            }
            catch(e:Error)
            {
            };
            this.hoverOpen = false;
            if (parent != null)
            {
                parent.removeChild(this);
            };
            this.rootClass = null;
            this.att = null;
        }

        private function strokeColor():uint
        {
            if (this.att.c != null)
            {
                return (uint(this.att.c));
            };
            switch (String(this.att.t))
            {
                case "item":
                    return (((!(this.att.it == null)) && (int(this.att.it.bUpg) == 1)) ? 16566089 : 13145646);
                case "gold":
                    return (MailArt.GOLD);
                case "ac":
                    return (0xFFB300);
                case "xp":
                    return (0x7CFC00);
                case "rep":
                    return (11894492);
                case "cp":
                    return (52479);
            };
            return (13145646);
        }

        private function drawSlot(_arg_1:Boolean):void
        {
            this.slot.x = 4;
            this.slot.y = 0;
            var _local_2:Graphics = this.slot.graphics;
            _local_2.clear();
            var _local_3:Matrix = new Matrix();
            _local_3.createGradientBox(56, 56, 0, 0, 0);
            _local_2.beginGradientFill(GradientType.RADIAL, [3812380, 1314312], [1, 1], [0, 0xFF], _local_3);
            _local_2.lineStyle(2, ((_arg_1) ? 16769162 : this.strokeColor()), 1, true);
            _local_2.drawRoundRect(1, 1, 54, 54, 16, 16);
            _local_2.endFill();
        }

        private function fallbackLink():String
        {
            switch (String(this.att.t))
            {
                case "gold":
                    return ("LPFIconGold");
                case "ac":
                    return ("LPFIconCoins");
                case "xp":
                    return ("xpBoost");
                case "rep":
                    return ("repBoost");
                case "cp":
                    return ("classBoost");
            };
            return (null);
        }

        private function drawIcon():void
        {
            var link:String;
            var fb:String;
            while (this.iconHolder.numChildren > 0)
            {
                this.iconHolder.removeChildAt(0);
            };
            this.iconHolder.graphics.clear();
            this.iconD = null;
            try
            {
                if (String(this.att.t) == "item")
                {
                    link = ((this.att.it != null) ? MailArt.itemLinkage(this.att.it) : "");
                    this.iconD = MailArt.icon(this.rootClass, link);
                    if (this.iconD == null)
                    {
                        this.iconD = MailArt.icon(this.rootClass, "iibag");
                    };
                }
                else
                {
                    this.iconD = MailArt.icon(this.rootClass, ((this.att.ic != null) ? String(this.att.ic) : ""));
                    if (this.iconD == null)
                    {
                        fb = this.fallbackLink();
                        if (fb != null)
                        {
                            this.iconD = MailArt.icon(this.rootClass, fb);
                        };
                    };
                };
            }
            catch(e:Error)
            {
                iconD = null;
            };
            this.iconHolder.x = (4 + 28);
            this.iconHolder.y = 28;
            if (this.iconD != null)
            {
                this.iconHolder.addChild(this.iconD);
                this.fitIcon(this.iconD);
            }
            else
            {
                this.drawStar();
            };
        }

        private function fitIcon(_arg_1:DisplayObject):void
        {
            var _local_2:Rectangle;
            var _local_3:Number;
            _local_2 = _arg_1.getBounds(_arg_1);
            if (((_local_2.width <= 0) || (_local_2.height <= 0)))
            {
                return;
            };
            _local_3 = Math.min((36 / _local_2.width), (36 / _local_2.height));
            if (_local_3 > 2)
            {
                _local_3 = 2;
            };
            _arg_1.scaleX = (_arg_1.scaleY = _local_3);
            _arg_1.x = (-(_local_2.x + (_local_2.width / 2)) * _local_3);
            _arg_1.y = (-(_local_2.y + (_local_2.height / 2)) * _local_3);
        }

        private function drawStar():void
        {
            var _local_4:int;
            var _local_5:Number;
            var _local_6:Number;
            var _local_7:Number;
            var _local_8:Number;
            var _local_1:Graphics = this.iconHolder.graphics;
            _local_1.clear();
            _local_1.beginFill(MailArt.GOLD);
            var _local_2:Number = 15;
            var _local_3:Number = 6;
            _local_4 = 0;
            while (_local_4 < 10)
            {
                _local_5 = ((-(Math.PI) / 2) + ((_local_4 * Math.PI) / 5));
                _local_6 = (((_local_4 % 2) == 0) ? _local_2 : _local_3);
                _local_7 = (Math.cos(_local_5) * _local_6);
                _local_8 = (Math.sin(_local_5) * _local_6);
                if (_local_4 == 0)
                {
                    _local_1.moveTo(_local_7, _local_8);
                }
                else
                {
                    _local_1.lineTo(_local_7, _local_8);
                };
                _local_4++;
            };
            _local_1.endFill();
        }

        private function drawAcMark():void
        {
            var _local_1:Boolean = (((String(this.att.t) == "item") && (!(this.att.it == null))) && (int(this.att.it.bCoins) == 1));
            this.acMarkTf.visible = _local_1;
            if (_local_1)
            {
                this.acMarkTf.text = "AC";
                this.acMarkTf.x = 6;
                this.acMarkTf.y = 3;
            };
        }

        private function drawQty():void
        {
            var _local_1:Number = Number(this.att.q);
            var _local_2:* = (String(this.att.t) == "item");
            var _local_3:Boolean = ((_local_2) ? (_local_1 > 1) : true);
            this.qtyTf.visible = _local_3;
            if (_local_3)
            {
                this.qtyTf.text = ((_local_2) ? ("x" + int(_local_1)) : MailArt.shortNum(_local_1));
                this.qtyTf.x = Math.round((57 - this.qtyTf.width));
                this.qtyTf.y = Math.round((54 - this.qtyTf.height));
            };
        }

        private function labelText():String
        {
            switch (String(this.att.t))
            {
                case "item":
                    return ((this.att.n != null) ? String(this.att.n) : "");
                case "gold":
                    return ("Gold");
                case "ac":
                    return ("AC");
                case "xp":
                    return ("XP");
                case "cp":
                    return ("Class Points");
            };
            return ((this.att.n != null) ? String(this.att.n) : "");
        }

        private function drawLabel():void
        {
            this.labelTf.text = this.labelText();
            MailArt.cover(this.labelTf);
            MailArt.fit(this.labelTf, 64);
            this.labelTf.x = Math.round((32 - (this.labelTf.width / 2)));
            this.labelTf.y = 58;
        }

        private function drawClaimState():void
        {
            while (this.checkHolder.numChildren > 0)
            {
                this.checkHolder.removeChildAt(0);
            };
            this.checkHolder.graphics.clear();
            if (this.iconD != null)
            {
                if (this.visualClaimed)
                {
                    this.iconD.filters = [new ColorMatrixFilter(GREY_MATRIX)];
                    this.iconD.alpha = 0.55;
                }
                else
                {
                    this.iconD.filters = [];
                    this.iconD.alpha = 1;
                };
            };
            if (this.visualClaimed)
            {
                MailArt.check(this.checkHolder.graphics, 54, 6, 8);
                if (this.shimmerBand != null)
                {
                    this.shimmerBand.visible = false;
                };
            };
        }

        private function buildShimmer():void
        {
            this.shimmerMask = new Shape();
            this.shimmerMask.graphics.beginFill(0xFFFFFF);
            this.shimmerMask.graphics.drawRoundRect(5, 1, 54, 54, 16, 16);
            this.shimmerMask.graphics.endFill();
            this.content.addChild(this.shimmerMask);
            this.shimmerBand = new Shape();
            var _local_1:Graphics = this.shimmerBand.graphics;
            var _local_2:Matrix = new Matrix();
            _local_2.createGradientBox(18, 90, (Math.PI / 2), -9, -45);
            _local_1.beginGradientFill(GradientType.LINEAR, [0xFFFFFF, 0xFFFFFF, 0xFFFFFF], [0, 0.35, 0], [0, 128, 0xFF], _local_2);
            _local_1.drawRect(-9, -45, 18, 90);
            _local_1.endFill();
            this.shimmerBand.rotation = 25;
            this.shimmerBand.y = 28;
            this.shimmerBand.mask = this.shimmerMask;
            this.shimmerBand.visible = false;
            this.content.addChild(this.shimmerBand);
        }

        private function tickShimmer(_arg_1:int):void
        {
            var _local_3:Number;
            var _local_2:Number = ((_arg_1 + (this.index * 350)) % SHIMMER_CYCLE);
            if (_local_2 < SHIMMER_MS)
            {
                this.shimmerBand.visible = true;
                _local_3 = (_local_2 / SHIMMER_MS);
                this.shimmerBand.x = (-16 + (_local_3 * 96));
            }
            else
            {
                this.shimmerBand.visible = false;
            };
        }

        private function tooltipText():String
        {
            var _local_2:Object;
            var _local_3:String;
            var _local_1:Number = Number(this.att.q);
            if (String(this.att.t) == "item")
            {
                _local_2 = this.att.it;
                _local_3 = (((!(_local_2 == null)) && (!(_local_2.sName == null))) ? String(_local_2.sName) : ((this.att.n != null) ? String(this.att.n) : ""));
                _local_3 = (_local_3 + ("\n" + (((!(_local_2 == null)) && (!(_local_2.sType == null))) ? String(_local_2.sType) : "")));
                if (((!(_local_2 == null)) && (Number(_local_2.iLvl) > 0)))
                {
                    _local_3 = (_local_3 + (", Level " + int(_local_2.iLvl)));
                };
                if (_local_1 > 1)
                {
                    _local_3 = (_local_3 + ("\nQuantity: " + MailArt.commas(_local_1)));
                };
                if (this.att.skip)
                {
                    _local_3 = (_local_3 + "\nYou already owned this item.");
                };
                return (_local_3);
            };
            if (((!(this.att.tip == null)) && (String(this.att.tip).length > 0)))
            {
                return (String(this.att.tip));
            };
            return ((MailArt.commas(_local_1) + " ") + ((this.att.n != null) ? String(this.att.n) : ""));
        }

        private function onRollOver(_arg_1:MouseEvent):void
        {
            try
            {
                this.drawSlot(true);
                if (this.rootClass != null)
                {
                    this.rootClass.ui.ToolTip.openWith({"str":this.tooltipText()});
                    this.hoverOpen = true;
                };
            }
            catch(err:Error)
            {
            };
        }

        private function onRollOut(_arg_1:MouseEvent):void
        {
            try
            {
                this.drawSlot(false);
                if (((this.hoverOpen) && (!(this.rootClass == null))))
                {
                    this.rootClass.ui.ToolTip.close();
                };
            }
            catch(err:Error)
            {
            };
            this.hoverOpen = false;
        }


    }
}//package liteAssets.draw

