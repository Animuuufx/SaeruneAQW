// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//QTrackerMC

package 
{
    import flash.display.MovieClip;
    import flash.display.SimpleButton;
    import flash.text.TextField;
    import liteAssets.mobile.TouchScroll;
    import flash.events.MouseEvent;
    import flash.events.Event;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import liteAssets.mobile.*;
    import flash.text.*;

    public class QTrackerMC extends MovieClip 
    {

        public var bMask:MovieClip;
        public var bg:MovieClip;
        public var close:SimpleButton;
        public var scr:MovieClip;
        public var txtDetail:TextField;
        public var rootClass:MovieClip;
        internal var qTouch:TouchScroll;
        internal var mDown:Boolean = false;
        internal var mbY:*;
        internal var mhY:*;
        internal var drag:Object = new Object();

        public function QTrackerMC():void
        {
            addFrameScript(0, this.frame1);
            visible = false;
        }

        private function initOpen():void
        {
            this.rootClass = MovieClip(this.stage.getChildAt(0));
            this.scr.hit.alpha = 0;
            this.txtDetail.autoSize = "left";
            this.close.addEventListener(MouseEvent.CLICK, this.onCloseClick, false, 0, true);
            this.addEventListener(MouseEvent.ROLL_OVER, this.onRollOver, false, 0, true);
            this.addEventListener(MouseEvent.ROLL_OUT, this.onRollOut, false, 0, true);
            this.addEventListener(MouseEvent.MOUSE_DOWN, this.onMoveClick, false, 0, true);
        }

        private function onCloseClick(_arg_1:MouseEvent):void
        {
            visible = false;
        }

        private function onRollOver(_arg_1:MouseEvent):void
        {
            this.bg.visible = true;
            this.scr.visible = (this.txtDetail.height > this.scr.height);
            this.close.visible = true;
        }

        private function onRollOut(_arg_1:MouseEvent):void
        {
            this.bg.visible = false;
            this.scr.visible = false;
            this.close.visible = false;
        }

        public function updateQuest():void
        {
            var _local_2:*;
            var _local_4:*;
            var _local_5:String;
            var _local_6:int;
            var _local_7:*;
            var _local_8:*;
            var _local_9:*;
            this.txtDetail.htmlText = "";
            var _local_1:int;
            for (_local_2 in this.rootClass.world.questTree)
            {
                _local_4 = this.rootClass.world.questTree[_local_2];
                if (_local_4.status != null)
                {
                    _local_1++;
                    this.txtDetail.htmlText = (this.txtDetail.htmlText + (("<font color='#00CC00'><b>" + _local_4.sName) + "</b></font>"));
                    if (((!(_local_4.turnin == null)) && (_local_4.turnin.length > 0)))
                    {
                        _local_5 = "";
                        _local_6 = 0;
                        while (_local_6 < _local_4.turnin.length)
                        {
                            _local_7 = this.rootClass.world.invTree[_local_4.turnin[_local_6].ItemID];
                            _local_8 = _local_7.sName;
                            _local_9 = int(_local_4.turnin[_local_6].iQty);
                            if (_local_6 > 0)
                            {
                                _local_5 = (_local_5 + ",<br>");
                            };
                            _local_5 = (_local_5 + ((((("    " + _local_8) + " ") + _local_7.iQty) + "/") + _local_9));
                            _local_6++;
                        };
                        this.txtDetail.htmlText = (this.txtDetail.htmlText + _local_5);
                    };
                };
            };
            if (_local_1 == 0)
            {
                this.txtDetail.htmlText = "You are not on any quest!";
            };
            this.close.x = ((this.txtDetail.x + this.txtDetail.textWidth) + 10);
            TouchTargets.pad(this.close, 0, 0, new Rectangle(0, 0, (this.close.x + 20), this.scr.y));
            this.bg.width = (this.close.x + 20);
            var _local_3:* = ((this.txtDetail.y + this.txtDetail.textHeight) + 10);
            if (_local_3 > 108)
            {
                _local_3 = 108;
            };
            this.bg.height = _local_3;
            if (this.qTouch != null)
            {
                this.qTouch.detach();
                this.qTouch = null;
            };
            if (this.txtDetail.height > this.scr.height)
            {
                this.scr.visible = true;
                this.scr.x = (this.close.x + 5);
                this.scr.hit.addEventListener(MouseEvent.MOUSE_DOWN, this.scrDown, false, 0, true);
                this.qTouch = TouchScroll.attach(this.txtDetail, this.touchPos, this.touchSet, this.touchMax);
            }
            else
            {
                this.scr.visible = false;
            };
        }

        private function touchMax():Number
        {
            return (Math.max(0, (this.txtDetail.height - this.scr.b.height)));
        }

        private function touchPos():Number
        {
            return (22 - this.txtDetail.y);
        }

        private function touchSet(_arg_1:Number):void
        {
            var _local_2:Number = (this.scr.b.height - this.scr.h.height);
            var _local_3:Number = this.touchMax();
            this.txtDetail.y = (22 - _arg_1);
            this.scr.h.y = ((_local_3 > 0) ? ((_arg_1 / _local_3) * _local_2) : 0);
        }

        private function scrDown(_arg_1:MouseEvent):*
        {
            this.mDown = true;
            this.mbY = int(mouseY);
            this.mhY = int(MovieClip(_arg_1.currentTarget.parent).h.y);
            stage.addEventListener(MouseEvent.MOUSE_UP, this.scrUp, false, 0, true);
            this.scr.h.addEventListener(Event.ENTER_FRAME, this.hEF, false, 0, true);
        }

        private function scrUp(_arg_1:MouseEvent):*
        {
            this.mDown = false;
            stage.removeEventListener(MouseEvent.MOUSE_UP, this.scrUp);
            this.scr.h.removeEventListener(Event.ENTER_FRAME, this.hEF);
        }

        private function hEF(_arg_1:Event):*
        {
            var _local_2:*;
            var _local_3:*;
            var _local_4:*;
            if (this.mDown)
            {
                this.scr.h.y = (this.mhY + (int(mouseY) - this.mbY));
                if ((this.scr.h.y + this.scr.h.height) > this.scr.b.height)
                {
                    this.scr.h.y = int((this.scr.b.height - this.scr.h.height));
                };
                if (this.scr.h.y < 0)
                {
                    this.scr.h.y = 0;
                };
                _local_2 = (-(this.scr.h.y) / (this.scr.b.height - this.scr.h.height));
                _local_3 = (this.txtDetail.height - this.scr.b.height);
                _local_4 = (int((_local_2 * _local_3)) + 22);
                this.txtDetail.y = _local_4;
            };
        }

        public function toggle():void
        {
            if (this.rootClass.litePreference.data.bDisQTracker)
            {
                visible = false;
                return;
            };
            if (visible)
            {
                this.scr.hit.removeEventListener(MouseEvent.MOUSE_DOWN, this.scrDown);
                this.scr.h.removeEventListener(Event.ENTER_FRAME, this.hEF);
                if (stage)
                {
                    stage.removeEventListener(MouseEvent.MOUSE_UP, this.scrUp);
                };
                if (stage)
                {
                    stage.removeEventListener(MouseEvent.MOUSE_UP, this.onMoveRelease);
                };
                this.removeEventListener(Event.ENTER_FRAME, this.onMoveEnterFrame);
            };
            visible = (!(visible));
            if (visible)
            {
                this.updateQuest();
            };
        }

        public function onMoveClick(_arg_1:MouseEvent):void
        {
            if ((((!(_arg_1.target == this.close)) && (!(_arg_1.target == this.scr.hit))) && (!(((!(this.qTouch == null)) && (Mobile.active)) && (_arg_1.target == this.txtDetail)))))
            {
                this.drag.ox = this.x;
                this.drag.oy = this.y;
                this.drag.mox = stage.mouseX;
                this.drag.moy = stage.mouseY;
                stage.addEventListener(MouseEvent.MOUSE_UP, this.onMoveRelease, false, 0, true);
                this.addEventListener(Event.ENTER_FRAME, this.onMoveEnterFrame, false, 0, true);
            };
        }

        public function onMoveRelease(_arg_1:MouseEvent):void
        {
            stage.removeEventListener(MouseEvent.MOUSE_UP, this.onMoveRelease);
            this.removeEventListener(Event.ENTER_FRAME, this.onMoveEnterFrame);
        }

        public function onMoveEnterFrame(_arg_1:Event):*
        {
            this.x = (this.drag.ox + (stage.mouseX - this.drag.mox));
            if (this.x < 0)
            {
                this.x = 0;
            };
            if ((this.x + this.bg.width) > 960)
            {
                this.x = (960 - this.bg.width);
            };
            this.y = (this.drag.oy + (stage.mouseY - this.drag.moy));
            if (this.y < 0)
            {
                this.y = 0;
            };
            if ((this.y + this.bg.height) > 500)
            {
                this.y = (500 - this.bg.height);
            };
        }

        internal function frame1():*
        {
            this.initOpen();
            stop();
        }


    }
}//package 

