// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//ToolTipMC

package 
{
    import flash.display.MovieClip;
    import flash.geom.ColorTransform;
    import flash.utils.Timer;
    import flash.events.TimerEvent;
    import flash.events.TextEvent;
    import flash.events.Event;
    import flash.events.MouseEvent;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import flash.text.*;
    import flash.net.*;
    import flash.utils.*;

    public class ToolTipMC extends MovieClip 
    {

        public var cnt:MovieClip;
        internal var world:MovieClip;
        internal var isOpen:Boolean = false;
        internal var mc:MovieClip;
        internal var rootClass:MovieClip;
        internal var data:Object;
        internal var tWidth:int;
        private var neutralCT:ColorTransform = new ColorTransform();
        private var blackCT:ColorTransform = new ColorTransform(0, 0, 0);
        public var tOpen:Timer = new Timer(200, 1);
        public var tClose:Timer = new Timer(10000, 1);

        public function ToolTipMC(_arg_1:MovieClip=null)
        {
            addFrameScript(0, this.frame1, 9, this.frame10);
            this.mc = MovieClip(this);
            this.rootClass = ((_arg_1) ? _arg_1 : MovieClip(stage.getChildAt(0)));
            this.world = this.rootClass.world;
            this.mc.cnt.visible = false;
            this.mc.cnt.ti.autoSize = "left";
            this.tWidth = this.mc.cnt.ti.width;
            this.mc.mouseEnabled = false;
            this.mc.mouseChildren = false;
            this.tOpen.addEventListener(TimerEvent.TIMER_COMPLETE, this.open, false, 0, true);
            this.tClose.addEventListener(TimerEvent.TIMER_COMPLETE, this.close, false, 0, true);
            addEventListener(MouseEvent.ROLL_OVER, this.onMouseOver, false, 0, true);
            addEventListener(MouseEvent.ROLL_OUT, this.onMouseOut, false, 0, true);
            this.mc.cnt.ti.addEventListener(TextEvent.LINK, this.onTextLink, false, 0, true);
        }

        public function openWith(_arg_1:*):*
        {
            this.data = _arg_1;
            this.tOpen.reset();
            this.tOpen.start();
            if (("closein" in this.data))
            {
                this.tClose.reset();
                this.tClose.delay = int(this.data.closein);
                this.tClose.start();
            };
        }

        public function open(_arg_1:TimerEvent):*
        {
            this.isOpen = true;
            this.mc.cnt.visible = true;
            this.mc.cnt.ti.width = this.tWidth;
            this.mc.cnt.ti.htmlText = this.data.str;
            this.mc.cnt.ti.width = (int(this.mc.cnt.ti.textWidth) + 6);
            this.mc.cnt.bg.width = (int(this.mc.cnt.ti.width) + 10);
            this.mc.cnt.bg.height = (int(this.mc.cnt.ti.height) + 8);
            if ((("invert" in this.data) && (this.data.invert)))
            {
                this.mc.cnt.bg.transform.colorTransform = this.blackCT;
            }
            else
            {
                this.mc.cnt.bg.transform.colorTransform = this.neutralCT;
            };
            if (("lowerright" in this.data))
            {
                this.mc.x = ((960 - this.mc.cnt.bg.width) - 4);
                this.mc.y = ((480 - this.mc.cnt.bg.height) - 4);
            }
            else
            {
                if ((("fromlocal" in this.data) && (this.data.fromlocal)))
                {
                    this.mc.x = (this.data.fromlocal.x - (this.mc.width / 2));
                    this.mc.y = ((this.data.fromlocal.y - this.mc.height) - 15);
                }
                else
                {
                    this.mc.x = ((this.rootClass.mouseX - (this.mc.width / 2)) - this.rootClass.ui.x);
                    this.mc.y = ((this.rootClass.mouseY - this.mc.height) - 15);
                    if ((this.mc.x + this.mc.cnt.bg.width) > 960)
                    {
                        this.mc.x = ((960 - this.mc.cnt.bg.width) - 10);
                    };
                    if (this.mc.x < 1)
                    {
                        this.mc.x = 1;
                    };
                    if (this.mc.y < 1)
                    {
                        this.mc.y = (this.rootClass.mouseY + 10);
                    };
                };
            };
            if (this.data.str.indexOf("href") > -1)
            {
                this.mc.mouseEnabled = false;
                this.mc.mouseChildren = true;
            }
            else
            {
                this.mc.mouseEnabled = false;
                this.mc.mouseChildren = false;
            };
            if ((("frommap" in this.data) && (this.data.frommap)))
            {
                this.mc.x = this.data.x;
                this.mc.y = this.data.y;
            }
            else
            {
                this.mc.x = int(this.mc.x);
                this.mc.y = int(this.mc.y);
            };
            this.mc.gotoAndPlay("in");
        }

        private function onTextLink(_arg_1:TextEvent):void
        {
            var _local_2:String = String(_arg_1.text.split("::")[0]).toLowerCase();
            if (_local_2 == "link")
            {
                navigateToURL(new URLRequest(_arg_1.text.split("::")[1]), "_blank");
            };
        }

        public function close(_arg_1:Event=null):*
        {
            this.isOpen = false;
            this.tOpen.reset();
            this.tClose.reset();
            this.mc.gotoAndPlay("out");
        }

        public function hide():*
        {
            this.mc.cnt.visible = false;
            this.mc.x = 1050;
            this.mc.y = 0;
        }

        private function onMouseOut(_arg_1:MouseEvent):void
        {
            if (this.tOpen.running)
            {
                this.tOpen.stop();
            };
            if (this.tClose.running)
            {
                this.tClose.stop();
            };
            this.close();
        }

        private function onMouseOver(_arg_1:MouseEvent):void
        {
            this.tClose.reset();
        }

        public function destroy():void
        {
            this.tOpen.stop();
            this.tOpen.removeEventListener(TimerEvent.TIMER_COMPLETE, this.open);
            this.tClose.stop();
            this.tClose.removeEventListener(TimerEvent.TIMER_COMPLETE, this.close);
            removeEventListener(MouseEvent.ROLL_OVER, this.onMouseOver);
            removeEventListener(MouseEvent.ROLL_OUT, this.onMouseOut);
            this.mc.cnt.ti.removeEventListener(TextEvent.LINK, this.onTextLink);
            this.tOpen = null;
            this.tClose = null;
        }

        internal function frame1():*
        {
            this.hide();
            stop();
        }

        internal function frame10():*
        {
            stop();
        }


    }
}//package 

