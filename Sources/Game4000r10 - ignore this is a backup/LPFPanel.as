// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//LPFPanel

package 
{
    import flash.display.MovieClip;
    import flash.geom.Rectangle;
    import flash.events.Event;
    import flash.events.MouseEvent;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import liteAssets.mobile.*;
    import flash.text.*;
    import liteAssets.draw.*;

    public class LPFPanel extends MovieClip 
    {

        public var frames:Array;
        public var w:int;
        public var h:int;
        public var xo:int;
        public var yo:int;
        public var xBuffer:int;
        public var yBuffer:int;
        public var frameID:int = 0;
        public var fParent:LPFLayout;
        public var bg:MovieClip;
        public var isOpen:Boolean = false;
        protected var fData:Object;
        protected var sMode:String;
        protected var closeType:String;
        protected var hideDir:String = "";
        protected var hidePad:int = 0;
        public var mcSearch:*;

        public function LPFPanel():void
        {
        }

        public function notify(_arg_1:Object):void
        {
            var _local_2:int;
            while (_local_2 < this.frames.length)
            {
                this.frames[_local_2].mc.notify(_arg_1);
                _local_2++;
            };
        }

        public function addFrame(_arg_1:Object):void
        {
            var _local_2:LPFFrame = (addChild(_arg_1.frame) as LPFFrame);
            _local_2.subscribeTo(this);
            this.frames.push({
                "mc":_local_2,
                "id":this.frameID++
            });
            _local_2.fOpen(_arg_1);
        }

        public function delFrame(_arg_1:LPFFrame):void
        {
            var _local_2:int;
            while (_local_2 < this.frames.length)
            {
                if (this.frames[_local_2].mc == _arg_1)
                {
                    this.frames[_local_2].fClose();
                    this.frames.splice(_local_2, 1);
                };
                _local_2++;
            };
        }

        public function subscribeTo(_arg_1:LPFLayout):void
        {
            this.fParent = _arg_1;
        }

        public function fOpen(_arg_1:Object):void
        {
            var _local_3:int;
            this.fData = _arg_1.fData;
            var _local_2:Object = _arg_1.r;
            x = _local_2.x;
            if (_local_2.y > -1)
            {
                y = _local_2.y;
            }
            else
            {
                _local_3 = this.fParent.numChildren;
                if (_local_3 > 1)
                {
                    y = ((this.fParent.getChildAt((_local_3 - 2)).y + this.fParent.getChildAt((_local_3 - 2)).height) + 10);
                }
                else
                {
                    y = 10;
                };
            };
            this.w = _local_2.w;
            this.h = _local_2.h;
            this.xo = x;
            this.yo = y;
        }

        public function fClose():void
        {
            Mobile.events.removeEventListener(Event.CHANGE, this.padClose);
            if (((!(this.bg == null)) && (!(this.bg.btnClose == null))))
            {
                this.bg.btnClose.removeEventListener(MouseEvent.CLICK, this.onCloseClick);
            };
            while (this.frames.length > 0)
            {
                this.frames[0].mc.fClose();
                this.frames.shift();
            };
            if (this.mcSearch)
            {
                this.mcSearch.reset();
            };
            this.mcSearch = null;
            MovieClip(this.fParent).delPanel(this);
        }

        public function fHide():void
        {
            this.isOpen = false;
            visible = false;
            switch (this.hideDir.toLowerCase())
            {
                case "left":
                    x = ((this.xo - this.w) - this.hidePad);
                    return;
                case "right":
                    x = ((this.xo + this.w) + this.hidePad);
                    return;
                case "top":
                    y = ((this.yo - this.h) - this.hidePad);
                    return;
                case "bottom":
                    y = ((this.yo + this.h) + this.hidePad);
                    return;
                case "":
            };
        }

        public function fShow(_arg_1:int=-1):void
        {
            this.isOpen = true;
            visible = true;
            if (_arg_1 > -1)
            {
                x = _arg_1;
            }
            else
            {
                x = this.xo;
            };
        }

        protected function drawBG(_arg_1:*=null):void
        {
            var _local_2:*;
            if (_arg_1 == null)
            {
                this.bg = (addChildAt(new LPFPanelBg(), 0) as MovieClip);
                this.bg.frame.width = this.w;
                this.bg.frame.height = this.h;
                this.bg.bg.width = (this.w - (6 * 2));
                this.bg.bg.height = (this.h - (5 * 2));
                this.bg.btnClose.x = (this.w - 31);
                this.bg.dragonRight.x = (this.bg.frame.width + 21);
                this.bg.tTitle.x = int(((this.w / 2) - (this.bg.tTitle.width / 2)));
            }
            else
            {
                this.bg = (addChildAt(new (_arg_1)(), 0) as MovieClip);
            };
            this.padClose();
            Mobile.events.removeEventListener(Event.CHANGE, this.padClose);
            Mobile.events.addEventListener(Event.CHANGE, this.padClose, false, 0, true);
            if (("sName" in this.fData))
            {
                this.bg.tTitle.text = this.fData.sName;
                this.bg.tTitle.textColor = 0xFFFFFF;
                _local_2 = MovieClip(stage.getChildAt(0)).world.shopinfo;
                if (_local_2)
                {
                    this.bg.tTitle.textColor = ((Number(_local_2.bUpgrd) == 1) ? 16566089 : 0xFFFFFF);
                    if (Number(_local_2.bStaff) == 1)
                    {
                        this.bg.tTitle.textColor = 0xFFFF00;
                    };
                };
            };
            if ((((MovieClip(stage.getChildAt(0)).ui.mcPopup.currentLabel.indexOf("Bank") > -1) || (this.fData.sName.toLowerCase() == "inventory")) || (this.fData.sName.toLowerCase() == "house inventory")))
            {
                if (!this.bg.getChildByName("mcInvSearch"))
                {
                    this.mcSearch = this.bg.addChild(new invSearch(MovieClip(stage.getChildAt(0))));
                    this.mcSearch.name = "mcInvSearch";
                    if (MovieClip(stage.getChildAt(0)).ui.mcPopup.currentLabel.indexOf("Bank") == -1)
                    {
                        this.mcSearch.x = 156;
                        this.mcSearch.y = 26;
                    }
                    else
                    {
                        this.mcSearch.x = 737;
                        this.mcSearch.y = 24;
                    };
                    this.bg.tTitle.visible = false;
                };
            };
        }

        private function padClose(_arg_1:Event=null):void
        {
            if (((this.bg == null) || (this.bg.btnClose == null)))
            {
                return;
            };
            if (!Mobile.active)
            {
                TouchTargets.unpad(this.bg.btnClose);
                return;
            };
            var _local_2:Rectangle = this.bg.btnClose.getBounds(this.bg);
            TouchTargets.pad(this.bg.btnClose, 0, 0, new Rectangle((_local_2.x - 14), (_local_2.y - 8), (_local_2.width + 24), (_local_2.height + 20)));
        }

        protected function onCloseClick(_arg_1:MouseEvent=null):void
        {
            switch (this.closeType)
            {
                case "hide":
                    this.fHide();
                    return;
                case "close":
                default:
                    this.mcSearch = null;
                    this.bg.btnClose.removeEventListener(MouseEvent.CLICK, this.onCloseClick);
                    this.fParent.fClose();
            };
        }


    }
}//package 

