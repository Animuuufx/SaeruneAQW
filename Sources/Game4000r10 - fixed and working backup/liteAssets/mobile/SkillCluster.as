// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.mobile.SkillCluster

package liteAssets.mobile
{
    import flash.display.Sprite;
    import flash.geom.ColorTransform;
    import flash.display.Shape;
    import flash.geom.Rectangle;
    import flash.display.Stage;
    import flash.utils.Timer;
    import flash.display.BitmapData;
    import flash.display.Bitmap;
    import flash.text.TextField;
    import flash.display.Graphics;
    import flash.display.MovieClip;
    import flash.events.MouseEvent;
    import flash.events.Event;
    import flash.events.TouchEvent;
    import flash.events.TimerEvent;
    import flash.geom.Matrix;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import flash.text.*;
    import flash.ui.*;
    import liteAssets.draw.*;
    import flash.utils.*;
    import flash.filters.*;

    public class SkillCluster extends Sprite 
    {

        private static const EXT_R:int = 63;
        private static const EXT_B:int = 19;
        private static const AA_S:int = 80;
        private static const SK_S:int = 58;
        private static const GAP:int = 6;
        private static const PX:Array = [0, -0.61, -1.08, -0.72, -0.06, 0.69];
        private static const PY:Array = [0, 0.75, 0.08, -0.63, -1.05, -0.76];
        private static const SK_K:Number = 0.667;
        private static const DPX:Number = -1.32;
        private static const DPY:Number = 0.74;
        private static const DASH_K:Number = 0.82;
        private static const DASH_OFF:Number = 0.4;
        private static const FIG:Array = [[112, 0, 132, 18, 133, 24, 126, 25, 117, 25, 112, 31, 108, 33, 106, 32, 103, 41, 100, 44, 95, 48, 91, 48, 89, 50, 93, 52, 100, 54, 101, 58, 101, 62, 97, 67, 95, 67, 88, 72, 81, 73, 80, 75, 77, 74, 72, 77, 72, 80, 68, 87, 69, 89, 66, 92, 64, 95, 59, 96, 57, 91, 57, 85, 58, 84, 60, 76, 58, 74, 59, 72, 62, 70, 68, 64, 68, 61, 70, 61, 66, 60, 62, 57, 59, 61, 50, 63, 46, 65, 43, 70, 41, 70, 34, 76, 27, 76, 26, 78, 23, 78, 14, 82, 11, 90, 12, 92, 10, 95, 8, 99, 3, 100, 1, 97, 0, 92, 0, 90, 1, 89, 1, 80, 0, 79, 0, 76, 6, 74, 7, 75, 14, 67, 14, 64, 17, 63, 22, 56, 31, 54, 33, 52, 42, 53, 48, 46, 52, 45, 57, 40, 61, 40, 64, 38, 68, 36, 69, 36, 70, 33, 72, 32, 73, 28, 75, 23, 65, 26, 64, 27, 63, 27, 62, 29, 56, 31, 53, 31, 46, 35, 46, 40, 43, 45, 37, 45, 34, 47, 31, 46, 30, 44, 32, 40, 30, 38, 30, 36, 31, 33, 31, 28, 46, 16, 51, 11, 62, 8, 62, 14, 63, 14, 64, 13, 68, 13, 78, 9, 83, 2, 87, 4, 90, 8]];
        private static const REF_X:Number = -1;
        private static const REF_Y:Number = -1;
        private static const REF_W:Number = 49.25;
        private static const REF_H:Number = 44.95;
        private static const CANCEL_SQ:int = 144;
        private static const REFRESH_TICKS:int = 50;
        private static const IDLE_ALPHA:Number = 0.92;
        public static const HOLD_HINT:String = "holdHint";
        private static const SWEEP_ALPHA:Number = 0.55;
        private static const CD_COLOR:uint = 16744458;
        private static const PRESS_GLOW:Array = [new GlowFilter(16767083, 0.8, 10, 10, 2, 2)];
        private static const NUM_GLOW:Array = [new GlowFilter(0, 1, 3, 3, 4, 2)];
        private static const CD_GLOW:Array = [new GlowFilter(0, 1, 4, 4, 3, 2)];
        private static const GLYPH_GLOW:Array = [new GlowFilter(0, 1, 3, 3, 8, 2)];
        private static const IDENT:ColorTransform = new ColorTransform();
        private static const DARK:ColorTransform = new ColorTransform(0.8, 0.8, 0.8);

        private var btns:Array = [];
        private var faces:Array = [];
        private var hits:Array = [];
        private var bmds:Array = [];
        private var pies:Array = [];
        private var cdTxts:Array = [];
        private var radii:Array = [];
        private var lastIcon:Array = [];
        private var lastAlpha:Array = [];
        private var lastTick:Array = [];
        private var lastDeg:Array = [];
        private var lastSec:Array = [];
        private var frame:Shape;
        private var ring:Sprite;
        private var handle:Sprite;
        private var hHit:Sprite;
        private var hFace:Shape;
        private var hFill:Shape;
        private var hold:HoldPress;
        private var hChev:Shape;
        private var dashBtn:Sprite;
        private var dashFace:Shape;
        private var dashGlyph:Shape;
        private var dashS:int;
        private var dashOk:Boolean = true;
        private var dashT:int = 0;
        private var hRect:Rectangle;
        private var hW:int;
        private var hH:int;
        private var hst:Stage;
        private var hPress:Boolean = false;
        private var hx:Number = 0;
        private var hy:Number = 0;
        private var _collapsed:Boolean = false;
        private var timer:Timer;
        private var st:Stage;
        private var pressed:int = -1;
        private var cancelled:Boolean = false;
        private var sx:Number = 0;
        private var sy:Number = 0;
        private var tick:int = 0;
        private var _shown:Boolean = false;
        private var _editing:Boolean = false;
        private var _extL:int;
        private var _extT:int;
        private var _extR:int = 63;
        private var _extB:int = 19;
        private var aaS:int;
        private var skS:int;
        private var gap:int;

        public function SkillCluster()
        {
            var _local_6:int;
            var _local_7:int;
            var _local_8:int;
            var _local_9:int;
            var _local_10:Number;
            var _local_11:Number;
            var _local_12:Sprite;
            var _local_13:Sprite;
            var _local_14:Sprite;
            var _local_15:BitmapData;
            var _local_16:Bitmap;
            var _local_17:Shape;
            var _local_18:Shape;
            var _local_19:TextField;
            super();
            mouseEnabled = false;
            var _local_1:Number = Mobile.uiScale;
            this.skS = Math.round((Math.max(SK_S, Mobile.touchPx(9)) * _local_1));
            this.aaS = Math.round((Math.max(AA_S, Mobile.touchPx(11)) * _local_1));
            this.gap = Math.round((GAP * Math.max((this.skS / SK_S), (this.aaS / AA_S))));
            var _local_2:int = this.aaS;
            var _local_3:int = this.skS;
            this.frame = new Shape();
            this.frame.visible = false;
            addChild(this.frame);
            this.ring = new Sprite();
            this.ring.mouseEnabled = false;
            addChild(this.ring);
            var _local_4:int;
            while (_local_4 < 6)
            {
                _local_6 = ((_local_4 == 0) ? _local_2 : _local_3);
                _local_7 = int(Math.round(((_local_6 * REF_H) / REF_W)));
                _local_8 = -(_local_6 >> 1);
                _local_9 = -(_local_7 >> 1);
                _local_10 = (_local_6 * 0.77);
                _local_11 = (_local_7 * 0.68);
                _local_12 = new Sprite();
                _local_13 = new Sprite();
                _local_13.graphics.beginFill(0, 0);
                _local_13.graphics.drawRoundRect(_local_8, _local_9, _local_6, _local_7, _local_10, _local_11);
                _local_13.graphics.endFill();
                _local_13.mouseEnabled = false;
                _local_12.addChild(_local_13);
                _local_12.hitArea = _local_13;
                _local_14 = new Sprite();
                _local_15 = new BitmapData(_local_6, _local_7, true, 0);
                _local_16 = new Bitmap(_local_15, "auto", true);
                _local_16.x = _local_8;
                _local_16.y = _local_9;
                _local_14.addChild(_local_16);
                _local_17 = new Shape();
                _local_18 = new Shape();
                _local_18.graphics.beginFill(0);
                _local_18.graphics.drawRoundRect(_local_8, _local_9, _local_6, _local_7, _local_10, _local_11);
                _local_18.graphics.endFill();
                _local_14.addChild(_local_17);
                _local_14.addChild(_local_18);
                _local_17.mask = _local_18;
                _local_19 = MailArt.tf(18, CD_COLOR, true);
                _local_19.filters = CD_GLOW;
                _local_19.visible = false;
                _local_14.addChild(_local_19);
                _local_14.addChild(this.badge(String((_local_4 + 1)), _local_8, (_local_9 + _local_7)));
                _local_12.addChild(_local_14);
                _local_12.mouseChildren = false;
                _local_12.alpha = IDLE_ALPHA;
                _local_12.visible = false;
                _local_12.addEventListener(MouseEvent.MOUSE_DOWN, this.onDown, false, 0, true);
                this.ring.addChild(_local_12);
                this.btns.push(_local_12);
                this.faces.push(_local_14);
                this.hits.push(_local_13);
                this.bmds.push(_local_15);
                this.pies.push(_local_17);
                this.cdTxts.push(_local_19);
                this.radii.push((Math.ceil((Math.sqrt(((_local_6 * _local_6) + (_local_7 * _local_7))) / 2)) + 2));
                this.lastIcon.push(null);
                this.lastAlpha.push(-1);
                this.lastTick.push(-(REFRESH_TICKS));
                this.lastDeg.push(-1);
                this.lastSec.push(0);
                _local_4++;
            };
            this.dashS = Math.round((this.skS * DASH_K));
            this.dashBtn = new Sprite();
            this.dashBtn.mouseChildren = false;
            this.dashFace = new Shape();
            this.dashFace.x = (this.dashFace.y = -(this.dashS >> 1));
            this.dashBtn.addChild(this.dashFace);
            this.dashGlyph = new Shape();
            this.dashGlyph.filters = GLYPH_GLOW;
            this.dashBtn.addChild(this.dashGlyph);
            var _local_5:Sprite = new Sprite();
            _local_5.graphics.beginFill(0, 0);
            _local_5.graphics.drawCircle(0, 0, ((this.dashS >> 1) + this.gap));
            _local_5.graphics.endFill();
            _local_5.mouseEnabled = false;
            this.dashBtn.addChild(_local_5);
            this.dashBtn.hitArea = _local_5;
            this.drawDash(false);
            this.dashBtn.addEventListener(MouseEvent.MOUSE_DOWN, this.onDashDown, false, 0, true);
            if (Multitouch.supportsTouchEvents)
            {
                Multitouch.inputMode = MultitouchInputMode.TOUCH_POINT;
                this.dashBtn.addEventListener(TouchEvent.TOUCH_BEGIN, this.onDashTouch, false, 0, true);
            };
            this.ring.addChild(this.dashBtn);
            this.handle = new Sprite();
            this.handle.mouseChildren = false;
            this.hHit = new Sprite();
            this.hHit.mouseEnabled = false;
            this.handle.addChild(this.hHit);
            this.handle.hitArea = this.hHit;
            this.hFace = new Shape();
            this.handle.addChild(this.hFace);
            this.hFill = new Shape();
            this.handle.addChild(this.hFill);
            this.hold = new HoldPress(this.hFill);
            this.hChev = new Shape();
            this.hChev.filters = GLYPH_GLOW;
            this.handle.addChild(this.hChev);
            this.handle.addEventListener(MouseEvent.MOUSE_DOWN, this.onHandleDown, false, 0, true);
            addChild(this.handle);
            this.layout();
            visible = false;
        }

        private function layout():void
        {
            var _local_18:int;
            var _local_19:int;
            var _local_1:Number = Math.max(this.aaS, (this.skS / SK_K));
            var _local_2:int = int(Math.round(((this.aaS * REF_H) / REF_W)));
            var _local_3:int = int(Math.round(((this.skS * REF_H) / REF_W)));
            var _local_4:int = (this.aaS - (this.aaS >> 1));
            var _local_5:Number = -(this.aaS >> 1);
            var _local_6:Number = -(_local_2 >> 1);
            var _local_7:Number = _local_4;
            var _local_8:Number = (_local_2 - (_local_2 >> 1));
            var _local_9:Array = [0];
            var _local_10:Array = [0];
            var _local_11:int = 1;
            while (_local_11 < 6)
            {
                _local_18 = Math.round((PX[_local_11] * _local_1));
                _local_19 = Math.round((PY[_local_11] * _local_1));
                _local_9.push(_local_18);
                _local_10.push(_local_19);
                _local_5 = Math.min(_local_5, (_local_18 - (this.skS >> 1)));
                _local_6 = Math.min(_local_6, (_local_19 - (_local_3 >> 1)));
                _local_7 = Math.max(_local_7, ((_local_18 - (this.skS >> 1)) + this.skS));
                _local_8 = Math.max(_local_8, ((_local_19 - (_local_3 >> 1)) + _local_3));
                _local_11++;
            };
            var _local_12:int = Math.round((DPX * _local_1));
            var _local_13:int = Math.round((DPY * _local_1));
            _local_5 = Math.min(_local_5, (_local_12 - (this.dashS >> 1)));
            _local_6 = Math.min(_local_6, (_local_13 - (this.dashS >> 1)));
            _local_8 = Math.max(_local_8, ((_local_13 - (this.dashS >> 1)) + this.dashS));
            this.hW = Math.round((_local_1 * 0.3));
            this.hH = Math.round((_local_1 * 0.62));
            _local_7 = Math.max(_local_7, ((_local_4 + this.gap) + this.hW));
            var _local_14:int = (EXT_R - _local_7);
            var _local_15:int = (EXT_B - _local_8);
            this._extL = -(_local_14 + _local_5);
            this._extT = -(_local_15 + _local_6);
            this._extR = EXT_R;
            this._extB = EXT_B;
            _local_11 = 0;
            while (_local_11 < 6)
            {
                this.btns[_local_11].x = (_local_14 + _local_9[_local_11]);
                this.btns[_local_11].y = (_local_15 + _local_10[_local_11]);
                _local_11++;
            };
            this.dashBtn.x = (_local_14 + _local_12);
            this.dashBtn.y = (_local_15 + _local_13);
            this.hFace.x = (this.hFill.x = (this.hChev.x = ((_local_14 + _local_7) - this.hW)));
            this.hFace.y = (this.hFill.y = (this.hChev.y = (_local_15 - (this.hH >> 1))));
            this.hRect = new Rectangle(((_local_14 + _local_4) + 2), ((_local_15 - (this.hH >> 1)) - this.gap), ((_local_7 - _local_4) - 2), (this.hH + (this.gap * 2)));
            var _local_16:Graphics = this.hHit.graphics;
            _local_16.clear();
            _local_16.beginFill(0, 0);
            _local_16.drawRect(this.hRect.x, this.hRect.y, this.hRect.width, this.hRect.height);
            _local_16.endFill();
            this.drawHandle(false);
            var _local_17:Graphics = this.frame.graphics;
            _local_17.clear();
            _local_17.lineStyle(2, MailArt.TRIM, 1);
            this.dashRect(_local_17, -(this._extL), -(this._extT), (this._extL + this._extR), (this._extT + this._extB));
        }

        public function get extL():int
        {
            return (this._extL);
        }

        public function get extT():int
        {
            return (this._extT);
        }

        public function get extR():int
        {
            return (this._extR);
        }

        public function get extB():int
        {
            return (this._extB);
        }

        public function get handleRect():Rectangle
        {
            return (this.hRect);
        }

        public function set collapsed(_arg_1:Boolean):void
        {
            if (_arg_1 == this._collapsed)
            {
                return;
            };
            this._collapsed = _arg_1;
            this.ring.visible = (!(_arg_1));
            if (_arg_1)
            {
                this.endPress();
            };
            this.drawHandle(false);
            if (((!(_arg_1)) && (this._shown)))
            {
                this.onTick(null);
            };
        }

        public function get shown():Boolean
        {
            return (this._shown);
        }

        public function set shown(_arg_1:Boolean):void
        {
            var _local_2:int;
            if (_arg_1 == this._shown)
            {
                return;
            };
            this._shown = _arg_1;
            visible = _arg_1;
            if (_arg_1)
            {
                this.timer = new Timer(100);
                this.timer.addEventListener(TimerEvent.TIMER, this.onTick, false, 0, true);
                this.timer.start();
                this.tick = 0;
                _local_2 = 0;
                while (_local_2 < 6)
                {
                    this.lastTick[_local_2] = -(REFRESH_TICKS);
                    _local_2++;
                };
                this.onTick(null);
            }
            else
            {
                this.endPress();
                this.endHandle();
                if (this.timer != null)
                {
                    this.timer.stop();
                    this.timer.removeEventListener(TimerEvent.TIMER, this.onTick);
                    this.timer = null;
                };
            };
        }

        public function set editing(_arg_1:Boolean):void
        {
            this._editing = _arg_1;
            this.frame.visible = _arg_1;
            if (_arg_1)
            {
                this.endPress();
                this.endHandle();
            };
        }

        public function destroy():void
        {
            this.shown = false;
            this.endPress();
            this.endHandle();
            this.handle.removeEventListener(MouseEvent.MOUSE_DOWN, this.onHandleDown);
            this.dashBtn.removeEventListener(MouseEvent.MOUSE_DOWN, this.onDashDown);
            this.dashBtn.removeEventListener(TouchEvent.TOUCH_BEGIN, this.onDashTouch);
            var _local_1:int;
            while (_local_1 < this.btns.length)
            {
                this.btns[_local_1].removeEventListener(MouseEvent.MOUSE_DOWN, this.onDown);
                this.clearSweep(_local_1);
                this.bmds[_local_1].dispose();
                _local_1++;
            };
            this.btns = [];
            this.bmds = [];
            if (parent != null)
            {
                parent.removeChild(this);
            };
        }

        private function slot(_arg_1:int):MovieClip
        {
            try
            {
                return (Mobile.game.ui.mcInterface.actBar.getChildByName(("i" + (_arg_1 + 1))) as MovieClip);
            }
            catch(e:Error)
            {
            };
            return (null);
        }

        private function badge(_arg_1:String, _arg_2:int, _arg_3:int):Sprite
        {
            var _local_4:Sprite = new Sprite();
            var _local_5:TextField = MailArt.tf(11, 0xFFFFFF, true);
            _local_5.text = _arg_1;
            _local_5.filters = NUM_GLOW;
            var _local_6:int = 14;
            var _local_7:int = Math.max(16, (Math.ceil(_local_5.textWidth) + 8));
            var _local_8:Graphics = _local_4.graphics;
            _local_8.lineStyle(1, MailArt.TRIM, 1, true);
            _local_8.beginFill(0x111111, 0.9);
            _local_8.drawRoundRect(0, 0, _local_7, _local_6, _local_6, _local_6);
            _local_8.endFill();
            _local_5.x = Math.round(((_local_7 - _local_5.width) / 2));
            _local_5.y = Math.round(((_local_6 - _local_5.height) / 2));
            _local_4.addChild(_local_5);
            _local_4.x = (_arg_2 + 2);
            _local_4.y = ((_arg_3 - _local_6) - 2);
            _local_4.mouseEnabled = false;
            _local_4.mouseChildren = false;
            return (_local_4);
        }

        private function onDown(_arg_1:MouseEvent):void
        {
            if (((this._editing) || (!(this._shown))))
            {
                return;
            };
            this.endPress();
            var _local_2:Sprite = Sprite(_arg_1.currentTarget);
            this.pressed = this.btns.indexOf(_local_2);
            this.cancelled = false;
            this.sx = _arg_1.stageX;
            this.sy = _arg_1.stageY;
            this.setPressed(this.pressed, true);
            this.st = _local_2.stage;
            this.st.addEventListener(MouseEvent.MOUSE_MOVE, this.onMove, false, 0, true);
            this.st.addEventListener(MouseEvent.MOUSE_UP, this.onUp, false, 0, true);
        }

        private function onMove(_arg_1:MouseEvent):void
        {
            if (((this.pressed < 0) || (this.cancelled)))
            {
                return;
            };
            var _local_2:Number = (_arg_1.stageX - this.sx);
            var _local_3:Number = (_arg_1.stageY - this.sy);
            if (((_local_2 * _local_2) + (_local_3 * _local_3)) >= CANCEL_SQ)
            {
                this.cancelled = true;
                this.setPressed(this.pressed, false);
            };
        }

        private function onUp(_arg_1:MouseEvent):void
        {
            var _local_4:MovieClip;
            var _local_2:int = this.pressed;
            var _local_3:Boolean = ((((_local_2 >= 0) && (!(this.cancelled))) && (this.btns[_local_2].visible)) && (this.hits[_local_2].hitTestPoint(_arg_1.stageX, _arg_1.stageY, true)));
            this.endPress();
            if (_local_3)
            {
                _local_4 = this.slot(_local_2);
                if (_local_4 != null)
                {
                    _local_4.dispatchEvent(new MouseEvent(MouseEvent.CLICK));
                };
            };
        }

        private function endPress():void
        {
            if (this.st != null)
            {
                this.st.removeEventListener(MouseEvent.MOUSE_MOVE, this.onMove);
                this.st.removeEventListener(MouseEvent.MOUSE_UP, this.onUp);
                this.st = null;
            };
            if (((this.pressed >= 0) && (this.pressed < this.btns.length)))
            {
                this.setPressed(this.pressed, false);
            };
            this.pressed = -1;
            this.cancelled = false;
        }

        private function onHandleDown(_arg_1:MouseEvent):void
        {
            if (((this._editing) || (!(this._shown))))
            {
                return;
            };
            this.endHandle();
            this.hst = this.handle.stage;
            if (this.hst == null)
            {
                return;
            };
            this.hPress = true;
            this.hx = _arg_1.stageX;
            this.hy = _arg_1.stageY;
            this.drawHandle(true);
            this.hst.addEventListener(MouseEvent.MOUSE_UP, this.onHandleUp, false, 0, true);
            this.hst.addEventListener(MouseEvent.MOUSE_MOVE, this.onHandleMove, false, 0, true);
            this.hst.addEventListener(Event.DEACTIVATE, this.onHandleLost, false, 0, true);
            this.hst.addEventListener(Event.MOUSE_LEAVE, this.onHandleLost, false, 0, true);
            if (!this._collapsed)
            {
                this.hold.start(this.hW, this.hH, this.onHoldDone);
            };
        }

        private function onHandleMove(_arg_1:MouseEvent):void
        {
            this.hx = _arg_1.stageX;
            this.hy = _arg_1.stageY;
            if (((this.hold.active) && (!(this.hHit.hitTestPoint(this.hx, this.hy, true)))))
            {
                this.hold.stop();
            };
        }

        private function onHandleLost(_arg_1:Event):void
        {
            this.endHandle();
        }

        private function onHoldDone():void
        {
            var _local_1:Boolean = ((this.hPress) && (this.hHit.hitTestPoint(this.hx, this.hy, true)));
            this.endHandle();
            if (_local_1)
            {
                dispatchEvent(new Event(Event.CHANGE));
            };
        }

        private function onHandleUp(_arg_1:MouseEvent):void
        {
            var _local_2:Boolean = ((this.hPress) && (this.hHit.hitTestPoint(_arg_1.stageX, _arg_1.stageY, true)));
            var _local_3:Boolean = this._collapsed;
            this.endHandle();
            if (((_local_2) && (_local_3)))
            {
                dispatchEvent(new Event(Event.CHANGE));
            }
            else
            {
                if (_local_2)
                {
                    dispatchEvent(new Event(HOLD_HINT));
                };
            };
        }

        private function endHandle():void
        {
            this.hold.stop();
            if (this.hst != null)
            {
                this.hst.removeEventListener(MouseEvent.MOUSE_UP, this.onHandleUp);
                this.hst.removeEventListener(MouseEvent.MOUSE_MOVE, this.onHandleMove);
                this.hst.removeEventListener(Event.DEACTIVATE, this.onHandleLost);
                this.hst.removeEventListener(Event.MOUSE_LEAVE, this.onHandleLost);
                this.hst = null;
            };
            if (this.hPress)
            {
                this.hPress = false;
                this.drawHandle(false);
            };
        }

        private function drawHandle(_arg_1:Boolean):void
        {
            NativeArt.menuFace(this.hFace.graphics, this.hW, this.hH, _arg_1);
            this.hFace.transform.colorTransform = ((_arg_1) ? DARK : IDENT);
            this.handle.alpha = ((_arg_1) ? 1 : IDLE_ALPHA);
            var _local_2:Graphics = this.hChev.graphics;
            _local_2.clear();
            var _local_3:Number = Math.min((this.hW / 28), (this.hH / 56));
            _local_2.lineStyle((3 * _local_3), 0xFFFFFF, 1, true, LineScaleMode.NORMAL, CapsStyle.ROUND, JointStyle.ROUND);
            var _local_4:Number = (((this._collapsed) ? -1 : 1) * _local_3);
            var _local_5:Number = (this.hW / 2);
            var _local_6:Number = (this.hH / 2);
            _local_2.moveTo((_local_5 - (4 * _local_4)), (_local_6 - (9 * _local_3)));
            _local_2.lineTo((_local_5 + (4 * _local_4)), _local_6);
            _local_2.lineTo((_local_5 - (4 * _local_4)), (_local_6 + (9 * _local_3)));
        }

        private function onDashDown(_arg_1:MouseEvent):void
        {
            this.fireDash();
        }

        private function onDashTouch(_arg_1:TouchEvent):void
        {
            if (!_arg_1.isPrimaryTouchPoint)
            {
                this.fireDash();
            };
        }

        private function fireDash():void
        {
            if ((((this._editing) || (!(this._shown))) || (this._collapsed)))
            {
                return;
            };
            if (MoveInput.requestDash())
            {
                this.dashT = getTimer();
                this.drawDash(true);
            };
        }

        private function drawDash(_arg_1:Boolean):void
        {
            var _local_6:Array;
            var _local_7:int;
            NativeArt.menuFace(this.dashFace.graphics, this.dashS, this.dashS, _arg_1);
            this.dashFace.transform.colorTransform = ((_arg_1) ? DARK : IDENT);
            this.dashBtn.filters = ((_arg_1) ? PRESS_GLOW : null);
            this.dashBtn.scaleX = (this.dashBtn.scaleY = ((_arg_1) ? 0.92 : 1));
            this.dashBtn.alpha = ((this.dashOk) ? ((_arg_1) ? 1 : IDLE_ALPHA) : DASH_OFF);
            var _local_2:Graphics = this.dashGlyph.graphics;
            _local_2.clear();
            var _local_3:Number = ((this.dashS * 0.5) / 100);
            var _local_4:Number = (-(this.dashS) * 0.22);
            var _local_5:Number = (-(this.dashS) * 0.25);
            for each (_local_6 in FIG)
            {
                _local_2.beginFill(0xFFFFFF);
                _local_2.moveTo((_local_4 + (_local_6[0] * _local_3)), (_local_5 + (_local_6[1] * _local_3)));
                _local_7 = 2;
                while (_local_7 < _local_6.length)
                {
                    _local_2.lineTo((_local_4 + (_local_6[_local_7] * _local_3)), (_local_5 + (_local_6[(_local_7 + 1)] * _local_3)));
                    _local_7 = (_local_7 + 2);
                };
                _local_2.endFill();
            };
            _local_2.lineStyle((this.dashS / 22), 0xFFFFFF, 0.85, true, LineScaleMode.NORMAL, CapsStyle.ROUND);
            _local_2.moveTo((_local_4 - (26 * _local_3)), (_local_5 + (10 * _local_3)));
            _local_2.lineTo((_local_4 + (14 * _local_3)), (_local_5 + (10 * _local_3)));
            _local_2.moveTo((_local_4 - (34 * _local_3)), (_local_5 + (27 * _local_3)));
            _local_2.lineTo((_local_4 + (12 * _local_3)), (_local_5 + (27 * _local_3)));
            _local_2.moveTo((_local_4 - (24 * _local_3)), (_local_5 + (44 * _local_3)));
            _local_2.lineTo((_local_4 + (6 * _local_3)), (_local_5 + (44 * _local_3)));
        }

        private function setPressed(_arg_1:int, _arg_2:Boolean):void
        {
            var _local_3:Sprite = this.faces[_arg_1];
            _local_3.scaleX = (_local_3.scaleY = ((_arg_2) ? 0.92 : 1));
            _local_3.filters = ((_arg_2) ? PRESS_GLOW : null);
            this.btns[_arg_1].alpha = ((_arg_2) ? 1 : IDLE_ALPHA);
        }

        private function onTick(_arg_1:TimerEvent):void
        {
            var _local_7:MovieClip;
            var _local_8:Sprite;
            var _local_9:Number;
            var _local_10:Number;
            var _local_11:Number;
            var _local_12:Number;
            this.tick++;
            if (this._collapsed)
            {
                return;
            };
            var _local_2:Number = 0;
            var _local_3:Number = 0;
            try
            {
                _local_2 = Math.min(Math.max(Number(Mobile.game.world.myAvatar.dataLeaf.sta.$tha), -1), 0.5);
            }
            catch(err:Error)
            {
            };
            try
            {
                _local_3 = (Number(Mobile.game.world.GCD) + 300);
            }
            catch(err2:Error)
            {
            };
            if (!(_local_3 > 0))
            {
                _local_3 = 0;
            };
            var _local_4:int = getTimer();
            var _local_5:Boolean = MoveInput.dashReady();
            if (((!(_local_5 == this.dashOk)) || ((this.dashT > 0) && ((_local_4 - this.dashT) > 140))))
            {
                this.dashOk = _local_5;
                if (((this.dashT > 0) && ((_local_4 - this.dashT) > 140)))
                {
                    this.dashT = 0;
                };
                this.drawDash((this.dashT > 0));
            };
            var _local_6:int;
            while (_local_6 < 6)
            {
                _local_7 = this.slot(_local_6);
                _local_8 = this.btns[_local_6];
                if ((((_local_7 == null) || (_local_7.actObj == null)) || ((_local_7.actObj.ref == "i1") && (!(_local_7.actObj.sArg1)))))
                {
                    if (_local_8.visible)
                    {
                        if (this.pressed == _local_6)
                        {
                            this.endPress();
                        };
                        _local_8.visible = false;
                    };
                    this.lastIcon[_local_6] = null;
                    this.clearSweep(_local_6);
                }
                else
                {
                    if (!_local_8.visible)
                    {
                        _local_8.visible = true;
                    };
                    _local_9 = ((_local_7.cnt != null) ? _local_7.cnt.alpha : 1);
                    if ((((!(_local_7 == this.lastIcon[_local_6])) || (!(_local_9 == this.lastAlpha[_local_6]))) || ((this.tick - this.lastTick[_local_6]) >= REFRESH_TICKS)))
                    {
                        if (_local_7 != this.lastIcon[_local_6])
                        {
                            this.clearSweep(_local_6);
                        };
                        this.lastIcon[_local_6] = _local_7;
                        this.lastAlpha[_local_6] = _local_9;
                        this.lastTick[_local_6] = this.tick;
                        this.drawIcon(_local_6, _local_7);
                    };
                    if ((((!(_local_7.icon2 == null)) && (_local_7.cd > 0)) && (!(_local_7.actObj.lock))))
                    {
                        _local_10 = Math.round((_local_7.cd * (1 - _local_2)));
                        _local_11 = (_local_4 - _local_7.tsg);
                        _local_12 = ((_local_10 > 0) ? (_local_11 / _local_10) : 1);
                        if (_local_12 < 0.99)
                        {
                            this.updateSweep(_local_6, _local_12, ((_local_7.cd > _local_3) ? int(Math.ceil(((_local_10 - _local_11) / 1000))) : 0));
                        }
                        else
                        {
                            this.clearSweep(_local_6);
                        };
                    }
                    else
                    {
                        this.clearSweep(_local_6);
                    };
                };
                _local_6++;
            };
        }

        private function drawIcon(_arg_1:int, _arg_2:MovieClip):void
        {
            var _local_3:BitmapData = this.bmds[_arg_1];
            _local_3.fillRect(_local_3.rect, 0);
            var _local_4:Number = Math.min((_local_3.width / REF_W), (_local_3.height / REF_H));
            var _local_5:Matrix = new Matrix(_local_4, 0, 0, _local_4, (((_local_3.width - (REF_W * _local_4)) / 2) - (REF_X * _local_4)), (((_local_3.height - (REF_H * _local_4)) / 2) - (REF_Y * _local_4)));
            try
            {
                _local_3.drawWithQuality(_arg_2, _local_5, null, null, null, true, StageQuality.HIGH);
            }
            catch(e:Error)
            {
            };
        }

        private function updateSweep(_arg_1:int, _arg_2:Number, _arg_3:int):void
        {
            var _local_5:TextField;
            var _local_4:int = int((Math.min(Math.max(_arg_2, 0), 1) * 360));
            if (_local_4 != this.lastDeg[_arg_1])
            {
                this.lastDeg[_arg_1] = _local_4;
                this.drawPie(this.pies[_arg_1], _local_4, this.radii[_arg_1]);
            };
            if (_arg_3 != this.lastSec[_arg_1])
            {
                this.lastSec[_arg_1] = _arg_3;
                _local_5 = this.cdTxts[_arg_1];
                _local_5.visible = (_arg_3 > 0);
                if (_arg_3 > 0)
                {
                    _local_5.text = String(_arg_3);
                    _local_5.x = -(Math.round((_local_5.width / 2)));
                    _local_5.y = -(Math.round((_local_5.height / 2)));
                };
            };
        }

        private function clearSweep(_arg_1:int):void
        {
            if (this.lastDeg[_arg_1] >= 0)
            {
                this.lastDeg[_arg_1] = -1;
                Shape(this.pies[_arg_1]).graphics.clear();
            };
            if (this.lastSec[_arg_1] != 0)
            {
                this.lastSec[_arg_1] = 0;
                TextField(this.cdTxts[_arg_1]).visible = false;
            };
        }

        private function drawPie(_arg_1:Shape, _arg_2:int, _arg_3:Number):void
        {
            var _local_9:Number;
            var _local_4:Graphics = _arg_1.graphics;
            _local_4.clear();
            if (_arg_2 >= 360)
            {
                return;
            };
            var _local_5:Number = (((_arg_2 - 90) * Math.PI) / 180);
            var _local_6:Number = (((360 - _arg_2) * Math.PI) / 180);
            var _local_7:int = int(Math.max(1, Math.ceil(((360 - _arg_2) / 10))));
            _local_4.beginFill(0, SWEEP_ALPHA);
            _local_4.moveTo(0, 0);
            var _local_8:int;
            while (_local_8 <= _local_7)
            {
                _local_9 = (_local_5 + ((_local_6 * _local_8) / _local_7));
                _local_4.lineTo((_arg_3 * Math.cos(_local_9)), (_arg_3 * Math.sin(_local_9)));
                _local_8++;
            };
            _local_4.lineTo(0, 0);
            _local_4.endFill();
        }

        private function dashRect(_arg_1:Graphics, _arg_2:Number, _arg_3:Number, _arg_4:Number, _arg_5:Number):void
        {
            this.dashLine(_arg_1, _arg_2, _arg_3, (_arg_2 + _arg_4), _arg_3);
            this.dashLine(_arg_1, (_arg_2 + _arg_4), _arg_3, (_arg_2 + _arg_4), (_arg_3 + _arg_5));
            this.dashLine(_arg_1, (_arg_2 + _arg_4), (_arg_3 + _arg_5), _arg_2, (_arg_3 + _arg_5));
            this.dashLine(_arg_1, _arg_2, (_arg_3 + _arg_5), _arg_2, _arg_3);
        }

        private function dashLine(_arg_1:Graphics, _arg_2:Number, _arg_3:Number, _arg_4:Number, _arg_5:Number):void
        {
            var _local_10:Number;
            var _local_6:Number = Math.sqrt((((_arg_4 - _arg_2) * (_arg_4 - _arg_2)) + ((_arg_5 - _arg_3) * (_arg_5 - _arg_3))));
            var _local_7:Number = ((_arg_4 - _arg_2) / _local_6);
            var _local_8:Number = ((_arg_5 - _arg_3) / _local_6);
            var _local_9:Number = 0;
            while (_local_9 < _local_6)
            {
                _local_10 = Math.min((_local_9 + 8), _local_6);
                _arg_1.moveTo((_arg_2 + (_local_7 * _local_9)), (_arg_3 + (_local_8 * _local_9)));
                _arg_1.lineTo((_arg_2 + (_local_7 * _local_10)), (_arg_3 + (_local_8 * _local_10)));
                _local_9 = (_local_9 + 13);
            };
        }


    }
}//package liteAssets.mobile

