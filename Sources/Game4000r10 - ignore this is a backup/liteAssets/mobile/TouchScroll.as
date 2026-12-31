// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.mobile.TouchScroll

package liteAssets.mobile
{
    import flash.display.InteractiveObject;
    import flash.display.Stage;
    import flash.events.MouseEvent;
    import flash.events.Event;
    import flash.events.*;
    import flash.utils.*;

    public class TouchScroll 
    {

        private static const THRESHOLD:Number = 8;
        private static const SAMPLE_MS:int = 100;
        private static const FLING_MIN:Number = 0.3;
        private static const FLING_STOP:Number = 0.05;
        private static const DECAY:Number = 0.94;
        private static var _dragging:Boolean = false;

        private var area:InteractiveObject;
        private var getPos:Function;
        private var setPos:Function;
        private var getMax:Function;
        private var horizontal:Boolean;
        private var st:Stage;
        private var down:Boolean = false;
        private var moved:Boolean = false;
        private var startStage:Number = 0;
        private var startPos:Number = 0;
        private var samples:Array = [];
        private var velocity:Number = 0;
        private var lastT:int = 0;
        private var flinging:Boolean = false;
        private var eating:Boolean = false;


        public static function attach(_arg_1:InteractiveObject, _arg_2:Function, _arg_3:Function, _arg_4:Function, _arg_5:Boolean=false):TouchScroll
        {
            var _local_6:TouchScroll = new (TouchScroll)();
            _local_6.area = _arg_1;
            _local_6.getPos = _arg_2;
            _local_6.setPos = _arg_3;
            _local_6.getMax = _arg_4;
            _local_6.horizontal = _arg_5;
            _arg_1.addEventListener(MouseEvent.MOUSE_DOWN, _local_6.onDown, true, 0, true);
            return (_local_6);
        }

        public static function get dragging():Boolean
        {
            return (_dragging);
        }


        public function detach():void
        {
            if (this.area != null)
            {
                this.area.removeEventListener(MouseEvent.MOUSE_DOWN, this.onDown, true);
            };
            this.endTrack();
            this.stopFling();
            this.stopEat();
            if (this.moved)
            {
                _dragging = false;
            };
            this.moved = false;
            this.area = null;
        }

        private function axis(_arg_1:MouseEvent):Number
        {
            return ((this.horizontal) ? _arg_1.stageX : _arg_1.stageY);
        }

        private function onDown(_arg_1:MouseEvent):void
        {
            if (((!(Mobile.active)) || (this.area == null)))
            {
                return;
            };
            this.stopFling();
            this.stopEat();
            this.endTrack();
            this.st = this.area.stage;
            if (this.st == null)
            {
                return;
            };
            this.down = true;
            this.moved = false;
            this.startStage = this.axis(_arg_1);
            this.startPos = Number(this.getPos());
            this.samples.length = 0;
            this.st.addEventListener(MouseEvent.MOUSE_MOVE, this.onMove, false, 0, true);
            this.st.addEventListener(MouseEvent.MOUSE_UP, this.onUp, false, 0, true);
            this.st.addEventListener(Event.DEACTIVATE, this.onAbort, false, 0, true);
            this.st.addEventListener(Event.MOUSE_LEAVE, this.onAbort, false, 0, true);
        }

        private function onMove(_arg_1:MouseEvent):void
        {
            if (!this.down)
            {
                return;
            };
            var _local_2:Number = this.axis(_arg_1);
            var _local_3:Number = (this.startStage - _local_2);
            if (!this.moved)
            {
                if (Math.abs(_local_3) < THRESHOLD)
                {
                    return;
                };
                this.moved = true;
                _dragging = true;
            };
            var _local_4:Number = Number(this.getMax());
            this.setPos(Math.max(0, Math.min(_local_4, (this.startPos + _local_3))));
            var _local_5:int = getTimer();
            this.samples.push(_local_5, _local_2);
            while (((this.samples.length > 2) && ((_local_5 - int(this.samples[0])) > SAMPLE_MS)))
            {
                this.samples.splice(0, 2);
            };
        }

        private function onUp(_arg_1:MouseEvent):void
        {
            var _local_5:Number;
            if (!this.down)
            {
                return;
            };
            var _local_2:int = getTimer();
            var _local_3:Stage = this.st;
            this.endTrack();
            if (!this.moved)
            {
                return;
            };
            _dragging = false;
            this.moved = false;
            this.eating = true;
            _local_3.addEventListener(MouseEvent.CLICK, this.eat, true, int.MAX_VALUE, true);
            _local_3.addEventListener(Event.ENTER_FRAME, this.stopEatFrame, false, 0, true);
            var _local_4:int = this.samples.length;
            this.velocity = 0;
            if (((_local_4 >= 4) && ((_local_2 - int(this.samples[(_local_4 - 2)])) <= SAMPLE_MS)))
            {
                _local_5 = (int(this.samples[(_local_4 - 2)]) - int(this.samples[0]));
                if (_local_5 > 0)
                {
                    this.velocity = ((Number(this.samples[(0 + 1)]) - Number(this.samples[(_local_4 - 1)])) / _local_5);
                };
            };
            if (Math.abs(this.velocity) > FLING_MIN)
            {
                this.lastT = _local_2;
                this.flinging = true;
                _local_3.addEventListener(Event.ENTER_FRAME, this.onFling, false, 0, true);
            };
        }

        private function onFling(_arg_1:Event):void
        {
            if (this.area == null)
            {
                this.stopFling();
                return;
            };
            var _local_2:int = getTimer();
            var _local_3:Number = (_local_2 - this.lastT);
            this.lastT = _local_2;
            var _local_4:Number = Number(this.getMax());
            var _local_5:Number = (Number(this.getPos()) + (this.velocity * _local_3));
            var _local_6:Boolean;
            if (_local_5 <= 0)
            {
                _local_5 = 0;
                _local_6 = true;
            }
            else
            {
                if (_local_5 >= _local_4)
                {
                    _local_5 = _local_4;
                    _local_6 = true;
                };
            };
            this.setPos(_local_5);
            this.velocity = (this.velocity * Math.pow(DECAY, (_local_3 / 33)));
            if (((_local_6) || (Math.abs(this.velocity) < FLING_STOP)))
            {
                this.stopFling();
            };
        }

        private function eat(_arg_1:MouseEvent):void
        {
            _arg_1.stopImmediatePropagation();
            this.stopEat();
        }

        private function stopEatFrame(_arg_1:Event):void
        {
            this.stopEat();
        }

        private function stopEat():void
        {
            if (!this.eating)
            {
                return;
            };
            this.eating = false;
            var _local_1:Stage = (((!(this.area == null)) && (!(this.area.stage == null))) ? this.area.stage : this.st);
            if (_local_1 == null)
            {
                return;
            };
            _local_1.removeEventListener(MouseEvent.CLICK, this.eat, true);
            _local_1.removeEventListener(Event.ENTER_FRAME, this.stopEatFrame);
        }

        private function stopFling():void
        {
            if (!this.flinging)
            {
                return;
            };
            this.flinging = false;
            var _local_1:Stage = (((!(this.area == null)) && (!(this.area.stage == null))) ? this.area.stage : this.st);
            if (_local_1 != null)
            {
                _local_1.removeEventListener(Event.ENTER_FRAME, this.onFling);
            };
        }

        private function onAbort(_arg_1:Event):void
        {
            if (!this.down)
            {
                return;
            };
            var _local_2:Stage = this.st;
            this.endTrack();
            if (this.moved)
            {
                _dragging = false;
                this.moved = false;
            };
            if (_local_2 != null)
            {
                _local_2.removeEventListener(Event.ENTER_FRAME, this.onFling);
            };
        }

        private function endTrack():void
        {
            this.down = false;
            if (this.st == null)
            {
                return;
            };
            this.st.removeEventListener(MouseEvent.MOUSE_MOVE, this.onMove);
            this.st.removeEventListener(MouseEvent.MOUSE_UP, this.onUp);
            this.st.removeEventListener(Event.DEACTIVATE, this.onAbort);
            this.st.removeEventListener(Event.MOUSE_LEAVE, this.onAbort);
        }


    }
}//package liteAssets.mobile

