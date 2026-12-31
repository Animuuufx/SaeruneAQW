// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//Killvis

package 
{
    import flash.events.EventDispatcher;
    import flash.utils.Timer;
    import flash.events.TimerEvent;
    import flash.display.*;
    import flash.events.*;
    import flash.utils.*;

    public class Killvis extends EventDispatcher 
    {

        internal var vobj:*;
        internal var vTimer:Timer = new Timer(1000, 1);

        public function Killvis()
        {
            this.vTimer.addEventListener(TimerEvent.TIMER, this.noVis, false, 0, true);
        }

        public function kill(_arg_1:Object, _arg_2:int):*
        {
            this.vobj = _arg_1;
            this.vTimer.delay = _arg_2;
            this.vTimer.reset();
            this.vTimer.start();
        }

        public function stopkill():*
        {
            if (((!(this.vTimer == null)) && (this.vTimer.running)))
            {
                this.vTimer.stop();
            };
        }

        public function resetkill():*
        {
            if (((!(this.vTimer == null)) && (this.vTimer.running)))
            {
                this.vTimer.reset();
                this.vTimer.start();
            };
        }

        public function noVis(_arg_1:TimerEvent):*
        {
            this.vobj.visible = false;
            MovieClip(MovieClip(this.vobj).parent).kv = null;
        }

        public function dispose():void
        {
            if (this.vTimer != null)
            {
                this.vTimer.stop();
                this.vTimer.removeEventListener(TimerEvent.TIMER, this.noVis);
                this.vTimer = null;
            };
            this.vobj = null;
        }


    }
}//package 

