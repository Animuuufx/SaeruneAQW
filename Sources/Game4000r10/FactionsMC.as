// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//FactionsMC

package 
{
    import flash.display.MovieClip;
    import liteAssets.mobile.TouchScroll;
    import flash.display.Stage;
    import flash.events.MouseEvent;
    import flash.display.DisplayObject;
    import flash.events.Event;
    import flash.display.*;
    import flash.events.*;
    import liteAssets.mobile.*;
    import flash.text.*;

    public class FactionsMC extends MovieClip 
    {

        public var cnt:MovieClip;
        public var world:MovieClip;
        public var rootClass:MovieClip;
        internal var isOpen:Boolean = false;
        internal var mc:MovieClip;
        internal var mDown:Boolean = false;
        internal var hRun:int = 0;
        internal var dRun:int = 0;
        internal var mbY:int = 0;
        internal var mhY:int = 0;
        internal var mbD:int = 0;
        private var touch:TouchScroll;
        private var wheelStage:Stage;
        internal var qly:int = 57;
        internal var iRepMax:int = 302500;
        public var factions:Array;

        public function FactionsMC():void
        {
            addFrameScript(0, this.frame1, 6, this.frame7, 11, this.frame12, 15, this.frame16);
            this.mc = MovieClip(this);
            this.mc.cnt.bg.btnClose.addEventListener(MouseEvent.CLICK, this.xClick);
        }

        public function open():*
        {
            this.rootClass = MovieClip(this.stage.getChildAt(0));
            this.world = this.rootClass.world;
            this.factions = this.world.myAvatar.factions;
            this.mc = MovieClip(this);
            if (!this.isOpen)
            {
                this.isOpen = true;
                this.mc.cnt.gotoAndPlay("intro");
            }
            else
            {
                this.isOpen = false;
                this.fClose();
            };
        }

        public function showFactionList():*
        {
            if (this.factions.length > 0)
            {
                this.buildFactionList();
            }
            else
            {
                this.showEmptyList();
            };
            this.mc.cnt.fList.visible = true;
            this.mc.cnt.fList.mHi.visible = false;
            this.mc.cnt.mouseChildren = true;
        }

        private function buildFactionList():*
        {
            var _local_2:MovieClip;
            var _local_1:Object = {};
            this.factions.sortOn("sName");
            var _local_3:* = 0;
            while (_local_3 < this.factions.length)
            {
                _local_1 = this.factions[_local_3];
                if (_local_1 != null)
                {
                    _local_2 = (this.mc.cnt.fList.addChild(new fProto()) as MovieClip);
                    _local_2.t1.htmlText = _local_1.sName;
                    _local_2.tRank.htmlText = ("Rank " + _local_1.iRank);
                    if (_local_1.iRank == "10")
                    {
                        _local_1.iSpillRep = 0;
                    };
                    _local_2.t2.htmlText = ((_local_1.iSpillRep + " <font color='#FF0000'>/</font> ") + _local_1.iRepToRank);
                    _local_2.addEventListener(MouseEvent.MOUSE_OVER, this.iMouseOver, false, 0, true);
                    _local_2.addEventListener(MouseEvent.MOUSE_OUT, this.iMouseOut, false, 0, true);
                    _local_2.hit.alpha = 0;
                    _local_2.y = (_local_3 * 20);
                    _local_2.x = 10;
                };
                _local_3++;
            };
            var _local_4:* = this.mc.cnt.scr;
            var _local_5:* = this.mc.cnt.bMask;
            var _local_6:* = this.mc.cnt.fList;
            _local_4.h.height = int(((_local_4.b.height / _local_6.height) * _local_4.b.height));
            this.hRun = (_local_4.b.height - _local_4.h.height);
            this.dRun = ((_local_6.height - _local_4.b.height) + 20);
            _local_4.h.y = 0;
            _local_6.oy = (_local_6.y = this.qly);
            _local_4.visible = false;
            _local_4.hit.alpha = 0;
            this.mDown = false;
            if (_local_6.height > _local_4.b.height)
            {
                _local_4.visible = true;
                _local_4.hit.addEventListener(MouseEvent.MOUSE_DOWN, this.scrDown, false, 0, true);
                _local_4.h.addEventListener(Event.ENTER_FRAME, this.hEF, false, 0, true);
                _local_6.addEventListener(Event.ENTER_FRAME, this.dEF, false, 0, true);
                this.attachTouch();
                this.attachWheel();
            };
            this.mc.cnt.scr.hit.buttonMode = true;
            this.mc.cnt.fList.iproto.visible = false;
        }

        private function fListClick(_arg_1:MouseEvent):*
        {
            var _local_2:* = MovieClip(_arg_1.currentTarget);
        }

        private function showEmptyList():*
        {
            var _local_1:* = this.mc.cnt.fList.addChild(new fProto());
            _local_1.t1.htmlText = '<font color="#DDDDDD">No Factions!</font>';
            _local_1.t2.visible = false;
            _local_1.tRank.visible = false;
            _local_1.hit.alpha = 0;
            _local_1.x = 10;
            this.mc.cnt.fList.iproto.visible = false;
            this.mc.cnt.scr.visible = false;
        }

        private function attachTouch():void
        {
            this.detachTouch();
            this.touch = TouchScroll.attach(this.mc.cnt, this.touchGet, this.touchSet, this.touchMax);
        }

        private function detachTouch():void
        {
            if (this.touch != null)
            {
                this.touch.detach();
                this.touch = null;
            };
        }

        private function attachWheel():void
        {
            this.detachWheel();
            this.wheelStage = stage;
            if (this.wheelStage != null)
            {
                this.wheelStage.addEventListener(MouseEvent.MOUSE_WHEEL, this.onStageWheel, true, 0, true);
            };
        }

        private function detachWheel():void
        {
            if (this.wheelStage == null)
            {
                return;
            };
            this.wheelStage.removeEventListener(MouseEvent.MOUSE_WHEEL, this.onStageWheel, true);
            this.wheelStage = null;
        }

        private function onStageWheel(_arg_1:MouseEvent):void
        {
            if (stage == null)
            {
                this.detachWheel();
                return;
            };
            if (((((this.mDown) || (this.hRun <= 0)) || (this.dRun <= 0)) || (!(this.mc.cnt.scr.visible))))
            {
                return;
            };
            var _local_2:DisplayObject = (_arg_1.target as DisplayObject);
            if (((_local_2 == null) || (!(this.mc.contains(_local_2)))))
            {
                return;
            };
            var _local_3:MovieClip = this.mc.cnt.scr.h;
            var _local_4:Number = (_local_3.y - (((_arg_1.delta * (20 / 3)) * this.hRun) / this.dRun));
            _local_3.y = ((_local_4 < 0) ? 0 : ((_local_4 > this.hRun) ? this.hRun : _local_4));
        }

        private function touchMax():Number
        {
            if (((this.hRun <= 0) || (this.dRun <= 0)))
            {
                return (0);
            };
            return (this.dRun);
        }

        private function touchGet():Number
        {
            if (this.hRun <= 0)
            {
                return (0);
            };
            return ((this.mc.cnt.scr.h.y / this.hRun) * this.dRun);
        }

        private function touchSet(_arg_1:Number):void
        {
            if ((((this.mDown) || (this.hRun <= 0)) || (this.dRun <= 0)))
            {
                return;
            };
            this.mc.cnt.scr.h.y = ((_arg_1 / this.dRun) * this.hRun);
        }

        private function scrDown(_arg_1:MouseEvent):*
        {
            this.mbY = int(mouseY);
            this.mhY = int(MovieClip(_arg_1.currentTarget.parent).h.y);
            this.mDown = true;
            stage.addEventListener(MouseEvent.MOUSE_UP, this.scrUp);
        }

        private function scrUp(_arg_1:MouseEvent):*
        {
            this.mDown = false;
            stage.removeEventListener(MouseEvent.MOUSE_UP, this.scrUp);
        }

        private function hEF(_arg_1:Event):*
        {
            var _local_2:*;
            if (this.mDown)
            {
                _local_2 = MovieClip(_arg_1.currentTarget.parent);
                this.mbD = (int(mouseY) - this.mbY);
                _local_2.h.y = (this.mhY + this.mbD);
                if ((_local_2.h.y + _local_2.h.height) > _local_2.b.height)
                {
                    _local_2.h.y = int((_local_2.b.height - _local_2.h.height));
                };
                if (_local_2.h.y < 0)
                {
                    _local_2.h.y = 0;
                };
            };
        }

        private function dEF(_arg_1:Event):*
        {
            var _local_2:* = MovieClip(_arg_1.currentTarget.parent).scr;
            var _local_3:* = MovieClip(_arg_1.currentTarget);
            var _local_4:* = (-(_local_2.h.y) / this.hRun);
            var _local_5:* = (int((_local_4 * this.dRun)) + _local_3.oy);
            if (Math.abs((_local_5 - _local_3.y)) > 0.2)
            {
                _local_3.y = (_local_3.y + ((_local_5 - _local_3.y) / 4));
            }
            else
            {
                _local_3.y = _local_5;
            };
        }

        public function xClick(_arg_1:MouseEvent=null):*
        {
            this.mc.gotoAndPlay("outro");
        }

        public function fClose():void
        {
            this.detachTouch();
            this.detachWheel();
            this.mc.cnt.bg.btnClose.removeEventListener(MouseEvent.CLICK, this.xClick);
            this.rootClass.ui.mcPopup.onClose();
        }

        private function bMouseOver(_arg_1:MouseEvent):*
        {
            var _local_2:* = MovieClip(_arg_1.currentTarget);
            _local_2.fx.visible = true;
        }

        private function bMouseOut(_arg_1:MouseEvent):*
        {
            var _local_2:* = MovieClip(_arg_1.currentTarget);
            _local_2.fx.visible = false;
        }

        private function setCT(_arg_1:*, _arg_2:*):*
        {
            var _local_3:* = _arg_1.transform.colorTransform;
            _local_3.color = _arg_2;
            _arg_1.transform.colorTransform = _local_3;
        }

        private function iMouseOver(_arg_1:MouseEvent):*
        {
            var _local_2:* = MovieClip(_arg_1.currentTarget);
            _local_2.parent.mHi.visible = true;
            _local_2.parent.mHi.y = _local_2.y;
        }

        private function iMouseOut(_arg_1:MouseEvent):*
        {
            var _local_2:* = MovieClip(_arg_1.currentTarget);
            _local_2.parent.mHi.visible = false;
        }

        internal function frame1():*
        {
            this.open();
        }

        internal function frame7():*
        {
            stop();
        }

        internal function frame12():*
        {
        }

        internal function frame16():*
        {
            this.fClose();
        }


    }
}//package 

