// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//Projectile

package 
{
    import flash.display.MovieClip;
    import flash.geom.Point;
    import flash.events.Event;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import flash.utils.*;

    public class Projectile extends MovieClip 
    {

        private const velocity:Number = 1500;

        private var rootClass:MovieClip;
        private var interPoint:Point = new Point();
        private var pointStart:Point;
        private var mc:MovieClip;
        private var startTime:Number = 0;
        private var curTime:Number;
        private var timeTotal:Number;
        private var mcParent:MovieClip;
        private var xPos:Number;
        private var yPos:Number;
        private var tempPoint:Point;

        public function Projectile(_arg_1:Point, _arg_2:Point, _arg_3:MovieClip, _arg_4:MovieClip)
        {
            this.rootClass = _arg_4;
            trace(((("start x: " + _arg_1.x) + " y: ") + _arg_1.y));
            trace(((("end x: " + _arg_2.x) + " y: ") + _arg_2.y));
            this.pointStart = _arg_1;
            this.interPoint.x = (_arg_2.x - _arg_1.x);
            trace(("inter.x: " + this.interPoint.x));
            this.interPoint.y = (_arg_2.y - _arg_1.y);
            this.mc = _arg_3;
            this.mc.scaleX = ((this.interPoint.x < 0) ? (this.mc.scaleX * -1) : this.mc.scaleX);
            this.mcParent = MovieClip(this.mc.parent);
            var _local_5:Number = (_arg_2.x - _arg_1.x);
            var _local_6:Number = (_arg_2.y - _arg_1.y);
            var _local_7:Number = Math.sqrt(((_local_5 * _local_5) + (_local_6 * _local_6)));
            this.timeTotal = (1000 * (_local_7 / this.velocity));
            trace(("total time: " + this.timeTotal));
            this.startTime = getTimer();
            trace("projectile set up");
            this.addEventListener(Event.ENTER_FRAME, this.onEnter, false, 0, true);
        }

        private function onEnter(_arg_1:Event):void
        {
            this.curTime = (getTimer() - this.startTime);
            this.curTime = ((this.curTime >= this.timeTotal) ? this.timeTotal : this.curTime);
            this.xPos = (this.pointStart.x + (this.interPoint.x * (this.curTime / this.timeTotal)));
            this.yPos = (this.pointStart.y + (this.interPoint.y * (this.curTime / this.timeTotal)));
            trace(((("global x: " + this.xPos) + " y: ") + this.yPos));
            this.mc.x = (this.pointStart.x + (this.interPoint.x * (this.curTime / this.timeTotal)));
            this.mc.y = (this.pointStart.y + (this.interPoint.y * (this.curTime / this.timeTotal)));
            if (this.curTime >= this.timeTotal)
            {
                this.mc.visible = false;
                trace("removing projectile");
                this.mcParent.removeChild(this.mc);
                this.removeEventListener(Event.ENTER_FRAME, this.onEnter);
                return;
            };
        }


    }
}//package 

