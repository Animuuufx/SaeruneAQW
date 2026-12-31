// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//cutsceneHandler

package 
{
    import flash.display.MovieClip;
    import flash.utils.Timer;
    import flash.events.Event;
    import flash.events.TimerEvent;

    public class cutsceneHandler 
    {

        private var rootClass:MovieClip;
        private var strMap:String;
        private var strFrame:String = "";
        private var strPad:String;
        private var changeMap:Boolean = false;
        private var strFile:String;
        private var cutFrame:String;
        private var cutPad:String;
        private var bDelayed:Boolean = false;
        private var cutTimer:Timer;
        private var polling:Boolean = false;
        private var waitTicks:int = 0;
        private var loadedTick:int = 0;
        private var baseChildren:int = 0;

        public function cutsceneHandler(_arg_1:MovieClip)
        {
            this.rootClass = _arg_1;
            this.startPoll();
        }

        private function startPoll():void
        {
            if (!this.polling)
            {
                this.polling = true;
                this.waitTicks = 0;
                this.loadedTick = 0;
                this.rootClass.addEventListener(Event.ENTER_FRAME, this.onReadyPoll, false, 0, true);
            };
        }

        public function isPending():Boolean
        {
            return (((this.polling) && (!(this.strFile == null))) || (!(this.cutTimer == null)));
        }

        public function setCutsceneTarget(_arg_1:String, _arg_2:String, _arg_3:String=""):void
        {
            this.strFrame = _arg_1;
            this.strPad = _arg_2;
            this.strMap = _arg_3;
            this.changeMap = (!(_arg_3 == ""));
        }

        public function transfer():void
        {
            trace("transfer");
            this.cancel();
            try
            {
                if (this.changeMap)
                {
                    this.rootClass.world.gotoTown(this.strMap, this.strFrame, this.strPad);
                }
                else
                {
                    if (this.strFrame != "")
                    {
                        trace(((("strFrame: " + this.strFrame) + " strPad: ") + this.strPad));
                        this.rootClass.world.moveToCell(this.strFrame, this.strPad);
                    };
                };
            }
            catch(e:Error)
            {
                trace(("transfer move failed: " + e.message));
            };
            this.rootClass.clearExternamSWF();
        }

        public function showCutscene(_arg_1:String, _arg_2:Boolean=false, _arg_3:String="Cut1", _arg_4:String="Left"):void
        {
            trace(((("showCutscene deferred: " + _arg_1) + " frame: ") + _arg_3));
            this.strFile = _arg_1;
            this.cutFrame = _arg_3;
            this.cutPad = _arg_4;
            this.bDelayed = _arg_2;
            this.startPoll();
        }

        private function onReadyPoll(_arg_1:Event):void
        {
            this.waitTicks++;
            var _local_2:* = this.rootClass.world;
            var _local_3:Boolean = (((!(_local_2 == null)) && (!(_local_2.map == null))) && (!(_local_2.mapLoadInProgress)));
            if (((_local_3) && (this.loadedTick == 0)))
            {
                this.loadedTick = this.waitTicks;
            };
            var _local_4:Boolean = ((_local_3) && ((_local_2.mapEntered) || ((this.waitTicks - this.loadedTick) >= 90)));
            if (((_local_4) && (this.strFile == null)))
            {
                _local_4 = false;
            };
            if (((!(_local_4)) && (this.waitTicks < 450)))
            {
                return;
            };
            this.polling = false;
            this.rootClass.removeEventListener(Event.ENTER_FRAME, this.onReadyPoll);
            if (this.strFile == null)
            {
                trace("cutscene poll expired with no showCutscene call");
                return;
            };
            trace(((("cutscene ready after " + this.waitTicks) + " ticks, mapEntered: ") + ((_local_2 != null) ? _local_2.mapEntered : "no world")));
            if (this.bDelayed)
            {
                this.cutTimer = new Timer(3000, 1);
                this.cutTimer.addEventListener(TimerEvent.TIMER, this.onCutTimer, false, 0, true);
                this.cutTimer.start();
            }
            else
            {
                this.fireCutscene();
            };
        }

        private function fireCutscene():void
        {
            trace(("fireCutscene: " + this.strFile));
            var _local_1:MovieClip = (this.rootClass.mcExtSWF as MovieClip);
            this.baseChildren = ((_local_1 != null) ? _local_1.numChildren : 0);
            this.rootClass.loadExternalSWF(this.strFile);
            this.waitTicks = 0;
            this.polling = true;
            this.rootClass.addEventListener(Event.ENTER_FRAME, this.onOverlayPoll, false, 0, true);
        }

        private function onOverlayPoll(_arg_1:Event):void
        {
            this.waitTicks++;
            var _local_2:MovieClip = (this.rootClass.mcExtSWF as MovieClip);
            var _local_3:Boolean = ((!(_local_2 == null)) && (_local_2.numChildren > this.baseChildren));
            if (((!(_local_3)) && (this.waitTicks < 450)))
            {
                return;
            };
            this.polling = false;
            this.rootClass.removeEventListener(Event.ENTER_FRAME, this.onOverlayPoll);
            trace(((("cutscene overlay " + ((_local_3) ? "shown" : "TIMED OUT")) + ", moving to ") + this.cutFrame));
            if (!_local_3)
            {
                this.rootClass.clearExternamSWF();
                return;
            };
            this.rootClass.world.moveToCell(this.cutFrame, this.cutPad);
        }

        private function onCutTimer(_arg_1:TimerEvent):void
        {
            this.cutTimer.stop();
            this.cutTimer.removeEventListener(TimerEvent.TIMER, this.onCutTimer);
            this.cutTimer = null;
            this.fireCutscene();
        }

        public function cancel():void
        {
            this.polling = false;
            this.rootClass.removeEventListener(Event.ENTER_FRAME, this.onReadyPoll);
            this.rootClass.removeEventListener(Event.ENTER_FRAME, this.onOverlayPoll);
            if (this.cutTimer != null)
            {
                this.cutTimer.stop();
                this.cutTimer.removeEventListener(TimerEvent.TIMER, this.onCutTimer);
                this.cutTimer = null;
            };
        }


    }
}//package 

