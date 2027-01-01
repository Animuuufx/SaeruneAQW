// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.mobile.HoldPress

package liteAssets.mobile
{
    import flash.display.Shape;
    import flash.display.Graphics;
    import flash.events.Event;
    import flash.events.*;
    import flash.utils.*;

    public class HoldPress 
    {

        public static const MS:int = 350;
        private static const FILL:uint = 0xFFCC00;
        private static const FILL_A:Number = 0.45;

        private var shape:Shape;
        private var w:Number = 0;
        private var h:Number = 0;
        private var t0:int = 0;
        private var done:Function;

        public function HoldPress(_arg_1:Shape)
        {
            this.shape = _arg_1;
        }

        public function get active():Boolean
        {
            return (!(this.done == null));
        }

        public function start(_arg_1:Number, _arg_2:Number, _arg_3:Function):void
        {
            this.stop();
            this.w = _arg_1;
            this.h = _arg_2;
            this.done = _arg_3;
            this.t0 = getTimer();
            this.shape.addEventListener(Event.ENTER_FRAME, this.onFrame, false, 0, true);
        }

        public function stop():void
        {
            this.shape.removeEventListener(Event.ENTER_FRAME, this.onFrame);
            this.shape.graphics.clear();
            this.done = null;
        }

        private function onFrame(_arg_1:Event):void
        {
            var _local_5:Function;
            var _local_2:Number = ((getTimer() - this.t0) / MS);
            if (_local_2 >= 1)
            {
                _local_5 = this.done;
                this.stop();
                if (_local_5 != null)
                {
                    (_local_5());
                };
                return;
            };
            var _local_3:Graphics = this.shape.graphics;
            _local_3.clear();
            var _local_4:Number = Math.max(0, ((this.h - 4) * _local_2));
            if (_local_4 > 0)
            {
                _local_3.beginFill(FILL, FILL_A);
                _local_3.drawRoundRect(2, ((this.h - 2) - _local_4), (this.w - 4), _local_4, 6, 6);
                _local_3.endFill();
            };
        }


    }
}//package liteAssets.mobile

