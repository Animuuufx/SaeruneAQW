// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//DFrameMC

package 
{
    import flash.display.MovieClip;
    import flash.geom.Rectangle;
    import flash.events.MouseEvent;
    import flash.display.*;
    import flash.text.*;
    import flash.filters.*;

    public class DFrameMC extends MovieClip 
    {

        private static const RARITY_GLOWS:Array = [new GlowFilter(0x666666, 1, 8, 8, 2, 1, false, false), new GlowFilter(0xFFFFFF, 1, 8, 8, 2, 1, false, false), new GlowFilter(0x66FF00, 1, 8, 8, 2, 1, false, false), new GlowFilter(2663679, 1, 8, 8, 2, 1, false, false), new GlowFilter(0xFF00FF, 1, 8, 8, 2, 1, false, false), new GlowFilter(0xFFCC00, 1, 8, 8, 2, 1, false, false), new GlowFilter(0xFF0000, 1, 8, 8, 2, 1, false, false)];

        public var cnt:DFrameMCcnt;
        internal var world:MovieClip;
        internal var rootClass:MovieClip;
        internal var fData:Object = null;
        internal var isOpen:Boolean = false;
        internal var iniFrameT:int = 0;
        internal var iniFrameC:int = 0;
        internal var durFrameT:int = 35;
        internal var durFrameC:int = 0;
        internal var mc:MovieClip;
        internal var rarityCA:Array = [0x666666, 0xFFFFFF, 0x66FF00, 2663679, 0xFF00FF, 0xFFCC00, 0xFF0000];
        public var fWidth:int = 175;
        public var fHeight:int = 38;
        public var fX:int = 0;
        public var fY:int = 0;

        public function DFrameMC(_arg_1:Object):void
        {
            addFrameScript(0, this.frame1, 2, this.frame3, 3, this.frame4, 8, this.frame9, 12, this.frame13);
            this.fData = _arg_1;
        }

        public function init():*
        {
            var _local_6:Number;
            this.mc = MovieClip(this);
            this.rootClass = MovieClip(stage.getChildAt(0));
            this.mc.cnt.strName.autoSize = "left";
            this.mc.cnt.strName.text = this.fData.sName;
            if (this.mc.cnt.strName.height > 20)
            {
                this.mc.cnt.strName.y = (this.mc.cnt.strName.y - int((this.mc.cnt.strName.height / 2)));
                if (this.mc.cnt.strName.y < 3)
                {
                    this.mc.cnt.strName.y = 3;
                };
            };
            this.mc.cnt.strType.text = (this.rootClass.getDisplaysType(this.fData) + ((Boolean(this.fData.bBank)) ? " added to Bank" : ""));
            if (this.fData.virtual)
            {
                this.mc.cnt.strType.text = "Gold Donation";
            };
            this.mc.cnt.strType.width = (int(this.mc.cnt.strType.textWidth) + 50);
            if (((this.fData.iQty > 1) && (!(this.fData.sES == "ar"))))
            {
                this.mc.cnt.strQ.text = ("x" + this.fData.iQty);
                this.mc.cnt.strQ.x = ((this.mc.cnt.bg.width - this.mc.cnt.strQ.width) - 7);
                this.mc.cnt.strQ.visible = true;
                this.mc.cnt.bg.width = (int(this.mc.cnt.strName.textWidth) + 75);
            }
            else
            {
                this.mc.cnt.strQ.x = 0;
                this.mc.cnt.strQ.visible = false;
                this.mc.cnt.bg.width = (int(this.mc.cnt.strName.textWidth) + 50);
            };
            if (((this.fData.iQty > 1) && (!(this.fData.sES == "ar"))))
            {
                this.mc.cnt.bg.width = (int(this.mc.cnt.strName.textWidth) + 50);
                this.mc.cnt.bg.width = (this.mc.cnt.bg.width + (this.mc.cnt.strQ.textWidth + 2));
                this.mc.cnt.fx1.width = this.mc.cnt.bg.width;
                this.mc.fWidth = this.mc.cnt.bg.width;
            }
            else
            {
                if (this.mc.cnt.strName.textWidth < this.mc.cnt.strType.textWidth)
                {
                    this.mc.cnt.bg.width = (int(this.mc.cnt.strType.textWidth) + 50);
                    this.mc.cnt.fx1.width = this.mc.cnt.bg.width;
                    this.mc.fWidth = this.mc.cnt.bg.width;
                };
            };
            if (this.mc.cnt.strType.width > this.mc.cnt.bg.width)
            {
                this.mc.cnt.bg.width = (int(this.mc.cnt.strType.textWidth) + 50);
            };
            this.mc.cnt.strQ.x = (this.mc.cnt.bg.width - 65);
            this.mc.cnt.fx1.width = this.mc.cnt.bg.width;
            this.fWidth = this.mc.cnt.bg.width;
            var _local_1:int = (((this.fData.iRty >= 0) && (this.fData.iRty < RARITY_GLOWS.length)) ? this.fData.iRty : 0);
            this.mc.cnt.bg.filters = [RARITY_GLOWS[_local_1]];
            this.mc.cnt.icon.removeAllChildren();
            var _local_2:* = "";
            if (this.fData.sType.toLowerCase() == "enhancement")
            {
                _local_2 = this.rootClass.getIconBySlot(this.fData.sES);
            }
            else
            {
                if (((this.fData.sType.toLowerCase() == "serveruse") || (this.fData.sType.toLowerCase() == "clientuse")))
                {
                    if (((("sFile" in this.fData) && (this.fData.sFile.length > 0)) && (!(this.rootClass.world.getClass(this.fData.sFile) == null))))
                    {
                        _local_2 = this.fData.sFile;
                    }
                    else
                    {
                        _local_2 = this.fData.sIcon;
                    };
                }
                else
                {
                    if ((((this.fData.sIcon == null) || (this.fData.sIcon == "")) || (this.fData.sIcon == "none")))
                    {
                        if (this.fData.sLink.toLowerCase() != "none")
                        {
                            _local_2 = "iidesign";
                        }
                        else
                        {
                            _local_2 = "iibag";
                        };
                    }
                    else
                    {
                        _local_2 = this.fData.sIcon;
                    };
                };
            };
            var _local_3:Class = (this.rootClass.world.getClass(_local_2) as Class);
            var _local_4:* = this.mc.cnt.icon.addChild(new (_local_3)());
            _local_4.scaleX = (_local_4.scaleY = ((String(this.fData.sType).toLowerCase() == "misc") ? 0.25 : 0.5));
            var _local_5:Rectangle = _local_4.getBounds(this.mc.cnt.icon);
            if (((_local_5.width > 30) || (_local_5.height > 30)))
            {
                _local_6 = (30 / Math.max(_local_5.width, _local_5.height));
                _local_4.scaleX = (_local_4.scaleX * _local_6);
                _local_4.scaleY = (_local_4.scaleY * _local_6);
            };
            this.mc.cnt.icon.filters = [RARITY_GLOWS[_local_1]];
            this.mc.cnt.fadedAC.visible = false;
            this.mc.cnt.icon.detailedCheck.visible = false;
        }

        private function closeClick(_arg_1:MouseEvent):*
        {
        }

        internal function frame1():*
        {
            visible = false;
        }

        internal function frame3():*
        {
            this.iniFrameC++;
            if (!(this.iniFrameC > (MovieClip(parent).getChildIndex(this) * 2)))
            {
                this.gotoAndPlay((currentFrame - 1));
            };
        }

        internal function frame4():*
        {
            visible = true;
        }

        internal function frame9():*
        {
            this.durFrameC++;
            if (!(this.durFrameC > (this.durFrameT + 5)))
            {
                this.gotoAndPlay((currentFrame - 1));
            };
        }

        internal function frame13():*
        {
            MovieClip(parent).removeChild(this);
            stop();
        }


    }
}//package 

