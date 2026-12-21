// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//DFrame2MC

package 
{
    import flash.display.MovieClip;
    import flash.display.DisplayObject;
    import liteAssets.draw.detailedCheck;
    import flash.geom.Rectangle;
    import flash.text.TextFormat;
    import flash.events.MouseEvent;
    import flash.display.*;
    import flash.events.*;
    import flash.text.*;
    import liteAssets.draw.*;
    import flash.filters.*;

    public class DFrame2MC extends MovieClip 
    {

        private static const RARITY_GLOWS:Array = [new GlowFilter(0x666666, 1, 8, 8, 2, 1, false, false), new GlowFilter(0xFFFFFF, 1, 8, 8, 2, 1, false, false), new GlowFilter(0x66FF00, 1, 8, 8, 2, 1, false, false), new GlowFilter(2663679, 1, 8, 8, 2, 1, false, false), new GlowFilter(0xFF00FF, 1, 8, 8, 2, 1, false, false), new GlowFilter(0xFFCC00, 1, 8, 8, 2, 1, false, false), new GlowFilter(0xFF0000, 1, 8, 8, 2, 1, false, false)];

        public var cnt:MovieClip;
        internal var world:MovieClip;
        internal var rootClass:MovieClip;
        internal var fData:Object = null;
        internal var isOpen:Boolean = false;
        internal var isClosing:Boolean = false;
        internal var iniFrameT:int = 0;
        internal var iniFrameC:int = 0;
        internal var durFrameT:int = 35;
        internal var durFrameC:int = 0;
        internal var mc:MovieClip;
        internal var rarityCA:Array = [0x666666, 0xFFFFFF, 0x66FF00, 2663679, 0xFF00FF, 0xFFCC00, 0xFF0000];
        public var fWidth:int = 250;
        public var fHeight:int = 86;
        public var fX:int = 0;
        public var fY:int = 0;

        public function DFrame2MC(_arg_1:Object):void
        {
            addFrameScript(3, this.frame4, 11, this.frame12);
            this.fData = _arg_1;
        }

        public function init():*
        {
            var AssetClass:Class;
            var mcIcon:DisplayObject;
            var iconFit:Number;
            var check:detailedCheck;
            var lb:Rectangle;
            var ib:Rectangle;
            var gb:Rectangle;
            var legend_format:TextFormat;
            this.mc = MovieClip(this);
            this.rootClass = MovieClip(stage.getChildAt(0));
            this.applyLayout();
            this.mc.cnt.ybtn.ti.mouseEnabled = false;
            this.mc.cnt.nbtn.ti.mouseEnabled = false;
            this.mc.cnt.strType.text = this.rootClass.getDisplaysType(this.fData);
            var mcFilter:* = this.mc.cnt.bg.filters;
            this.mc.cnt.icon.removeAllChildren();
            var sIcon:String = "";
            if (this.fData.sType.toLowerCase() == "enhancement")
            {
                sIcon = this.rootClass.getIconBySlot(this.fData.sES);
            }
            else
            {
                if (((this.fData.sType.toLowerCase() == "serveruse") || (this.fData.sType.toLowerCase() == "clientuse")))
                {
                    if (((("sFile" in this.fData) && (this.fData.sFile.length > 0)) && (!(this.rootClass.world.getClass(this.fData.sFile) == null))))
                    {
                        sIcon = this.fData.sFile;
                    }
                    else
                    {
                        sIcon = this.fData.sIcon;
                    };
                }
                else
                {
                    if ((((this.fData.sIcon == null) || (this.fData.sIcon == "")) || (this.fData.sIcon == "none")))
                    {
                        if (this.fData.sLink.toLowerCase() != "none")
                        {
                            sIcon = "iidesign";
                        }
                        else
                        {
                            sIcon = "iibag";
                        };
                    }
                    else
                    {
                        sIcon = this.fData.sIcon;
                    };
                };
            };
            try
            {
                AssetClass = (this.rootClass.world.getClass(sIcon) as Class);
                mcIcon = this.mc.cnt.icon.addChild(new (AssetClass)());
            }
            catch(e:Error)
            {
                AssetClass = (rootClass.world.getClass("iibag") as Class);
                mcIcon = mc.cnt.icon.addChild(new (AssetClass)());
            };
            mcIcon.scaleX = (mcIcon.scaleY = ((String(this.fData.sType).toLowerCase() == "misc") ? 0.25 : 0.5));
            var iconB:Rectangle = mcIcon.getBounds(this.mc.cnt.icon);
            if (((iconB.width > 30) || (iconB.height > 30)))
            {
                iconFit = (30 / Math.max(iconB.width, iconB.height));
                mcIcon.scaleX = (mcIcon.scaleX * iconFit);
                mcIcon.scaleY = (mcIcon.scaleY * iconFit);
            };
            var rarityIdx:int = (((this.fData.iRty >= 0) && (this.fData.iRty < RARITY_GLOWS.length)) ? this.fData.iRty : 0);
            this.mc.cnt.icon.filters = [RARITY_GLOWS[rarityIdx]];
            if (this.isOwned(this.fData.bHouse, this.fData.ItemID))
            {
                check = new detailedCheck();
                this.mc.cnt.icon.addChild(check);
                lb = check.getBounds(check);
                ib = mcIcon.getBounds(this.mc.cnt.icon);
                if (lb.height > 0)
                {
                    check.scaleX = (check.scaleY = (ib.height / lb.height));
                };
                gb = check.getBounds(this.mc.cnt.icon);
                check.x = (check.x + (((ib.x + (ib.width / 2)) - (gb.x + (gb.width / 2))) + (ib.height / 2)));
                check.y = (check.y + ((ib.y + (ib.height / 2)) - (gb.y + (gb.height / 2))));
            };
            if (this.fData.bUpg)
            {
                legend_format = this.mc.cnt.strName.defaultTextFormat;
                legend_format.color = 16566089;
                this.mc.cnt.strName.setTextFormat(legend_format);
            };
            this.mc.cnt.fadedAC.visible = (this.fData.bCoins == 1);
            this.mc.cnt.ybtn.buttonMode = true;
            this.mc.cnt.nbtn.buttonMode = true;
            this.mc.cnt.ybtn.addEventListener(MouseEvent.CLICK, this.yClick, false, 0, true);
            this.mc.cnt.ybtn.addEventListener(MouseEvent.MOUSE_OVER, this.yMouseOver, false, 0, true);
            this.mc.cnt.ybtn.addEventListener(MouseEvent.MOUSE_OUT, this.yMouseOut, false, 0, true);
            this.mc.cnt.nbtn.addEventListener(MouseEvent.CLICK, this.nClick, false, 0, true);
            this.mc.cnt.nbtn.addEventListener(MouseEvent.MOUSE_OVER, this.nMouseOver, false, 0, true);
            this.mc.cnt.nbtn.addEventListener(MouseEvent.MOUSE_OUT, this.nMouseOut, false, 0, true);
            if (this.rootClass.litePreference.data.bDraggable)
            {
                this.mc.addEventListener(MouseEvent.MOUSE_DOWN, this.dStartDrag, false, 0, true);
                this.mc.addEventListener(MouseEvent.MOUSE_UP, this.dStopDrag, false, 0, true);
            };
        }

        private function applyLayout():void
        {
            this.mc.cnt.strName.autoSize = "left";
            this.mc.cnt.strName.text = this.fData.sName;
            if (this.fData.iQty > 1)
            {
                this.mc.cnt.strName.text = (this.mc.cnt.strName.text + (" x" + this.fData.iQty));
            };
            this.mc.cnt.bg.width = Math.max(((this.mc.cnt.strName.x + int(this.mc.cnt.strName.textWidth)) + 15), 250);
            this.mc.cnt.ybtn.bg.width = Math.round((this.mc.cnt.bg.width / 2));
            this.mc.cnt.nbtn.bg.width = Math.round((this.mc.cnt.bg.width - this.mc.cnt.ybtn.bg.width));
            this.mc.cnt.nbtn.x = this.mc.cnt.ybtn.width;
            this.mc.cnt.ybtn.ti.x = (((this.mc.cnt.ybtn.bg.width / 2) - (this.mc.cnt.ybtn.ti.textWidth / 2)) + 4);
            this.mc.cnt.nbtn.ti.x = (((this.mc.cnt.nbtn.bg.width / 2) - (this.mc.cnt.nbtn.ti.textWidth / 2)) - 4);
            if (this.fData.bCoins == 1)
            {
                this.mc.cnt.fadedAC.x = (this.mc.cnt.bg.width - 115);
            };
        }

        public function addQuantity(_arg_1:int):void
        {
            if (((_arg_1 <= 0) || (this.isClosing)))
            {
                return;
            };
            this.fData.iQty = (this.fData.iQty + _arg_1);
            this.applyLayout();
        }

        public function isOwned(_arg_1:Boolean, _arg_2:*):Boolean
        {
            var _local_3:*;
            for each (_local_3 in ((_arg_1) ? this.rootClass.world.myAvatar.houseitems : this.rootClass.world.myAvatar.items))
            {
                if (_local_3.ItemID == _arg_2)
                {
                    return (true);
                };
            };
            if (this.rootClass.world.bankinfo.isItemInBank(_arg_2))
            {
                return (true);
            };
            return (false);
        }

        private function dStartDrag(_arg_1:MouseEvent):void
        {
            _arg_1.currentTarget.startDrag();
        }

        private function dStopDrag(_arg_1:MouseEvent):void
        {
            _arg_1.currentTarget.stopDrag();
        }

        private function yClick(_arg_1:MouseEvent):*
        {
            var _local_3:*;
            var _local_4:*;
            var _local_2:Boolean = InvCat.isFullFor(this.rootClass.world.myAvatar.items, this.fData, this.rootClass.world.myAvatar.objData.iBagSlots);
            if (((this.rootClass.isHouseItem(this.fData)) && (this.rootClass.world.myAvatar.houseitems.length >= this.rootClass.world.myAvatar.objData.iHouseSlots)))
            {
                this.rootClass.MsgBox.notify("House Inventory Full!");
            }
            else
            {
                if (((!(this.rootClass.isHouseItem(this.fData))) && (_local_2)))
                {
                    this.rootClass.MsgBox.notify(((InvCat.isMisc(this.fData)) ? "Misc Inventory Full!" : "Item Inventory Full!"));
                }
                else
                {
                    _local_3 = MovieClip(_arg_1.currentTarget);
                    _local_4 = MovieClip(_local_3.parent.parent);
                    this.setCT(_local_3.bg, 3385873);
                    _local_4.cnt.ybtn.mouseEnabled = false;
                    _local_4.cnt.ybtn.mouseChildren = false;
                    this.rootClass.sfc.sendXtMessage("zm", "getDrop", [this.fData.ItemID], "str", this.rootClass.world.curRoom);
                    this.isClosing = true;
                };
            };
        }

        private function nClick(_arg_1:MouseEvent):*
        {
            var _local_2:* = MovieClip(_arg_1.currentTarget);
            var _local_3:* = MovieClip(_local_2.parent.parent);
            this.setCT(_local_2.bg, 0xFF0000);
            _local_3.mouseChildren = false;
            this.isClosing = true;
            this.killButtons();
            _local_3.gotoAndPlay("out");
        }

        private function yMouseOver(_arg_1:MouseEvent):*
        {
            var _local_2:* = MovieClip(_arg_1.currentTarget);
            this.setCT(_local_2.bg, 0x222222);
        }

        private function yMouseOut(_arg_1:MouseEvent):*
        {
            var _local_2:* = MovieClip(_arg_1.currentTarget);
            this.setCT(_local_2.bg, 0);
        }

        private function nMouseOver(_arg_1:MouseEvent):*
        {
            var _local_2:* = MovieClip(_arg_1.currentTarget);
            this.setCT(_local_2.bg, 0x222222);
        }

        private function nMouseOut(_arg_1:MouseEvent):*
        {
            var _local_2:* = MovieClip(_arg_1.currentTarget);
            this.setCT(_local_2.bg, 0);
        }

        private function killButtons():void
        {
            this.mc.cnt.ybtn.removeEventListener(MouseEvent.CLICK, this.yClick);
            this.mc.cnt.ybtn.removeEventListener(MouseEvent.MOUSE_OVER, this.yMouseOver);
            this.mc.cnt.ybtn.removeEventListener(MouseEvent.MOUSE_OUT, this.yMouseOut);
            this.mc.cnt.nbtn.removeEventListener(MouseEvent.CLICK, this.nClick);
            this.mc.cnt.nbtn.removeEventListener(MouseEvent.MOUSE_OVER, this.nMouseOver);
            this.mc.cnt.nbtn.removeEventListener(MouseEvent.MOUSE_OUT, this.nMouseOut);
            if (this.mc.hasEventListener(MouseEvent.MOUSE_DOWN))
            {
                this.mc.removeEventListener(MouseEvent.MOUSE_DOWN, this.dStartDrag);
                this.mc.removeEventListener(MouseEvent.MOUSE_UP, this.dStopDrag);
            };
        }

        public function fClose():void
        {
            this.killButtons();
            MovieClip(this).parent.removeChild(this);
        }

        private function setCT(_arg_1:*, _arg_2:*):*
        {
            var _local_3:* = _arg_1.transform.colorTransform;
            _local_3.color = _arg_2;
            _arg_1.transform.colorTransform = _local_3;
        }

        internal function frame4():*
        {
            stop();
        }

        internal function frame12():*
        {
            this.fClose();
        }


    }
}//package 

