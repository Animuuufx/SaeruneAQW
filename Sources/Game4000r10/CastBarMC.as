// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//CastBarMC

package 
{
    import flash.display.MovieClip;
    import flash.events.Event;
    import flash.display.*;
    import flash.events.*;
    import flash.text.*;

    public class CastBarMC extends MovieClip 
    {

        public var cnt:MovieClip;
        public var o:Object = null;
        public var isOpen:Boolean = false;
        public var callback:Object = null;
        public var state:int = -1;
        public var dur:int = 1000;
        private var world:MovieClip;
        private var rootClass:MovieClip;
        private var mc:MovieClip;
        private var run:int;
        private var ts:Number;
        private var date:Date;

        public function CastBarMC():void
        {
            addFrameScript(0, this.frame1, 4, this.frame5, 5, this.frame6, 9, this.frame10);
        }

        public function init():void
        {
            this.mc = MovieClip(this);
            this.rootClass = MovieClip(stage.getChildAt(0));
        }

        public function fOpenWith(_arg_1:*):void
        {
            var _local_2:*;
            var _local_3:*;
            this.o = _arg_1;
            this.isOpen = true;
            switch (this.o.typ)
            {
                case "sia":
                    this.state = this.o.args.ID;
                case "generic":
                    this.mc.cnt.t1.text = this.o.txt;
                    _local_2 = this.mc.cnt.fill;
                    _local_3 = this.mc.cnt.fillMask;
                    _local_3.x = int((_local_2.x - _local_3.width));
                    this.run = int((_local_2.x - _local_3.x));
                    this.date = new Date();
                    this.ts = Number(this.date.getTime());
                    this.dur = int((1000 * this.o.dur));
                    _local_3.removeEventListener(Event.ENTER_FRAME, this.slide);
                    _local_3.addEventListener(Event.ENTER_FRAME, this.slide);
                    this.mc.cnt.tip.removeEventListener(Event.ENTER_FRAME, this.tipFollow);
                    this.mc.cnt.tip.addEventListener(Event.ENTER_FRAME, this.tipFollow);
                    this.mc.gotoAndPlay("in");
                    return;
            };
        }

        public function fClose():void
        {
            var _local_1:*;
            if (this.isOpen)
            {
                this.o = null;
                this.state = -1;
                this.isOpen = false;
                _local_1 = this.mc.cnt.fillMask;
                _local_1.removeEventListener(Event.ENTER_FRAME, this.slide);
                this.mc.cnt.tip.removeEventListener(Event.ENTER_FRAME, this.tipFollow);
                this.mc.gotoAndPlay("out");
                this.rootClass.world.myAvatar.pMC.endAction();
            };
        }

        private function slide(_arg_1:Event):void
        {
            var _local_2:* = MovieClip(_arg_1.currentTarget);
            this.date = new Date();
            var _local_3:* = (this.date.getTime() - this.ts);
            var _local_4:* = (_local_3 / this.dur);
            if (_local_4 >= 1)
            {
                this.mc.gotoAndPlay("out");
                _local_2.removeEventListener(Event.ENTER_FRAME, this.slide);
                this.mc.cnt.tip.removeEventListener(Event.ENTER_FRAME, this.tipFollow);
                this.fCallback();
                this.fClose();
            }
            else
            {
                _local_2.x = ((this.mc.cnt.fill.x - this.mc.cnt.fillMask.width) + (this.run * _local_4));
            };
        }

        private function tipFollow(_arg_1:Event):void
        {
            var _local_2:* = this.mc.cnt.tip;
            var _local_3:* = this.mc.cnt.fillMask;
            _local_2.x = ((_local_3.x + _local_3.width) - _local_2.width);
        }

        private function fCallback():void
        {
            if (this.o.msg != null)
            {
                this.rootClass.chatF.pushMsg("event", this.o.msg, "SERVER", "", 0);
            };
            if (this.o.callback != null)
            {
                if (this.o.args != null)
                {
                    this.o.callback(this.o.args);
                }
                else
                {
                    this.o.callback();
                };
            };
            if (this.o.xtObj != null)
            {
                this.rootClass.sfc.sendXtMessage("zm", this.o.xtObj.cmd, this.o.xtObj.args, "str", this.rootClass.world.curRoom);
            };
        }

        internal function frame1():*
        {
            this.cnt.visible = false;
            this.init();
            stop();
        }

        internal function frame5():*
        {
            this.cnt.visible = true;
            this.cnt.tip.visible = true;
        }

        internal function frame6():*
        {
            stop();
        }

        internal function frame10():*
        {
            this.cnt.tip.visible = false;
        }


    }
}//package 

