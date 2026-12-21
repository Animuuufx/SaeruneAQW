// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.mobile.Joystick

package liteAssets.mobile
{
    import flash.display.Sprite;
    import flash.display.Bitmap;
    import flash.display.Shape;
    import flash.display.Stage;
    import flash.display.BitmapData;
    import flash.geom.Rectangle;
    import flash.geom.Point;
    import flash.events.MouseEvent;
    import flash.events.Event;
    import flash.display.InteractiveObject;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import flash.utils.*;

    public class Joystick extends Sprite 
    {

        public static const PAD:int = 183;
        private static const BG:int = 119;
        private static const HANDLE:int = 86;
        private static const DEAD:Number = 12;
        private static const RIM:Number = 30;
        private static const IDLE_ALPHA:Number = 0.698;
        private static const PRESS_ALPHA:Number = 1;
        private static const LIMIT_Y:int = 500;
        private static const TAP_DIST_SQ:int = 100;
        private static const TAP_MS:int = 400;

        private var hit:Sprite;
        private var gfx:Sprite;
        private var bgBmp:Bitmap;
        private var handleBmp:Bitmap;
        private var outline:Shape;
        private var cx:Number = 91.5;
        private var cy:Number = 91.5;
        private var st:Stage;
        private var down:Boolean = false;
        private var sx:Number = 0;
        private var sy:Number = 0;
        private var t0:int = 0;
        private var moved:Boolean = false;
        private var _locked:Boolean = false;
        private var lox:Number = 0;
        private var loy:Number = 0;

        public function Joystick()
        {
            this.hit = new Sprite();
            addChild(this.hit);
            this.gfx = new Sprite();
            this.gfx.mouseEnabled = false;
            this.gfx.mouseChildren = false;
            addChild(this.gfx);
            this.bgBmp = new Bitmap();
            this.handleBmp = new Bitmap();
            this.bgBmp.alpha = IDLE_ALPHA;
            this.handleBmp.alpha = IDLE_ALPHA;
            this.gfx.addChild(this.bgBmp);
            this.gfx.addChild(this.handleBmp);
            this.gfx.visible = false;
            this.outline = new Shape();
            this.outline.visible = false;
            addChild(this.outline);
            this.setZone(new Rectangle(0, 0, PAD, PAD));
            JoyArt.get("bg", this.onBg);
            JoyArt.get("handle", this.onHandle);
            this.layout(0, 0);
            this.hit.addEventListener(MouseEvent.MOUSE_DOWN, this.onDown, false, 0, true);
        }

        private function onBg(_arg_1:BitmapData):void
        {
            if (this.bgBmp == null)
            {
                return;
            };
            this.bgBmp.bitmapData = _arg_1;
            this.bgBmp.smoothing = true;
            this.bgBmp.width = BG;
            this.bgBmp.height = BG;
            this.layout(this.lox, this.loy);
        }

        private function onHandle(_arg_1:BitmapData):void
        {
            if (this.handleBmp == null)
            {
                return;
            };
            this.handleBmp.bitmapData = _arg_1;
            this.handleBmp.smoothing = true;
            this.handleBmp.width = HANDLE;
            this.handleBmp.height = HANDLE;
            this.layout(this.lox, this.loy);
        }

        private function layout(_arg_1:Number, _arg_2:Number):void
        {
            this.lox = _arg_1;
            this.loy = _arg_2;
            this.bgBmp.x = (this.cx - (BG / 2));
            this.bgBmp.y = (this.cy - (BG / 2));
            this.handleBmp.x = ((this.cx + _arg_1) - (HANDLE / 2));
            this.handleBmp.y = ((this.cy + _arg_2) - (HANDLE / 2));
        }

        public function setZone(_arg_1:Rectangle):void
        {
            this.hit.graphics.clear();
            this.hit.graphics.beginFill(0, 0);
            this.hit.graphics.drawRect(_arg_1.x, _arg_1.y, _arg_1.width, _arg_1.height);
            this.hit.graphics.endFill();
            this.outline.graphics.clear();
            this.outline.graphics.lineStyle(2, 15255671, 1);
            this.outline.graphics.drawRect(_arg_1.x, _arg_1.y, _arg_1.width, _arg_1.height);
        }

        public function get pressed():Boolean
        {
            return (this.down);
        }

        public function set editing(_arg_1:Boolean):void
        {
            this._locked = _arg_1;
            this.outline.visible = _arg_1;
            if (_arg_1)
            {
                this.release();
            };
            this.gfx.visible = _arg_1;
        }

        public function release():void
        {
            var _local_1:Boolean;
            if (this.st != null)
            {
                this.st.removeEventListener(MouseEvent.MOUSE_MOVE, this.onMove);
                this.st.removeEventListener(MouseEvent.MOUSE_UP, this.onUp);
                this.st.removeEventListener(Event.DEACTIVATE, this.onLost);
                this.st.removeEventListener(Event.MOUSE_LEAVE, this.onLost);
                this.st = null;
            };
            _local_1 = this.down;
            this.down = false;
            this.cx = (PAD / 2);
            this.cy = (PAD / 2);
            this.layout(0, 0);
            this.handleBmp.alpha = IDLE_ALPHA;
            this.gfx.visible = this._locked;
            if (_local_1)
            {
                MoveInput.setStick(0, 0);
            };
        }

        public function destroy():void
        {
            this.release();
            this.hit.removeEventListener(MouseEvent.MOUSE_DOWN, this.onDown);
            if (parent != null)
            {
                parent.removeChild(this);
            };
        }

        private function onDown(_arg_1:MouseEvent):void
        {
            if (((this._locked) || (stage == null)))
            {
                return;
            };
            this.release();
            var _local_2:Point = globalToLocal(new Point(_arg_1.stageX, _arg_1.stageY));
            var _local_3:Number = (BG / 2);
            this.cx = Math.max((_local_3 - x), Math.min(((960 - _local_3) - x), _local_2.x));
            this.cy = Math.max((_local_3 - y), Math.min(((LIMIT_Y - _local_3) - y), _local_2.y));
            this.sx = _arg_1.stageX;
            this.sy = _arg_1.stageY;
            this.t0 = getTimer();
            this.moved = false;
            this.down = true;
            this.handleBmp.alpha = PRESS_ALPHA;
            this.gfx.visible = true;
            this.layout(0, 0);
            MoveInput.setStick(0, 0);
            this.st = stage;
            this.st.addEventListener(MouseEvent.MOUSE_MOVE, this.onMove, false, 0, true);
            this.st.addEventListener(MouseEvent.MOUSE_UP, this.onUp, false, 0, true);
            this.st.addEventListener(Event.DEACTIVATE, this.onLost, false, 0, true);
            this.st.addEventListener(Event.MOUSE_LEAVE, this.onLost, false, 0, true);
        }

        private function onMove(_arg_1:MouseEvent):void
        {
            if (!this.down)
            {
                return;
            };
            var _local_2:Number = (_arg_1.stageX - this.sx);
            var _local_3:Number = (_arg_1.stageY - this.sy);
            if (((_local_2 * _local_2) + (_local_3 * _local_3)) >= TAP_DIST_SQ)
            {
                this.moved = true;
            };
            var _local_4:Point = globalToLocal(new Point(_arg_1.stageX, _arg_1.stageY));
            var _local_5:Number = (_local_4.x - this.cx);
            var _local_6:Number = (_local_4.y - this.cy);
            var _local_7:Number = Math.sqrt(((_local_5 * _local_5) + (_local_6 * _local_6)));
            if (_local_7 < DEAD)
            {
                this.layout(0, 0);
                MoveInput.setStick(0, 0);
            }
            else
            {
                this.moved = true;
                this.layout(((_local_5 / _local_7) * RIM), ((_local_6 / _local_7) * RIM));
                MoveInput.setStick((_local_5 / _local_7), (_local_6 / _local_7));
            };
        }

        private function onLost(_arg_1:Event):void
        {
            this.release();
        }

        private function onUp(_arg_1:MouseEvent):void
        {
            var _local_2:Boolean = ((!(this.moved)) && ((getTimer() - this.t0) < TAP_MS));
            var _local_3:Number = _arg_1.stageX;
            var _local_4:Number = _arg_1.stageY;
            var _local_5:Stage = this.st;
            this.release();
            if (((_local_2) && (!(_local_5 == null))))
            {
                this.forwardTap(_local_5, _local_3, _local_4);
            };
        }

        private function forwardTap(_arg_1:Stage, _arg_2:Number, _arg_3:Number):void
        {
            var _local_4:InteractiveObject = TapPick.at(_arg_1, _arg_2, _arg_3, parent, null, true);
            if (((_local_4 == null) || (_local_4 == _arg_1)))
            {
                return;
            };
            var _local_5:Point = _local_4.globalToLocal(new Point(_arg_2, _arg_3));
            _local_4.dispatchEvent(new MouseEvent(MouseEvent.MOUSE_DOWN, true, false, _local_5.x, _local_5.y, null, false, false, false, true));
            if (_local_4.stage == null)
            {
                return;
            };
            _local_4.dispatchEvent(new MouseEvent(MouseEvent.MOUSE_UP, true, false, _local_5.x, _local_5.y));
            if (_local_4.stage != null)
            {
                _local_4.dispatchEvent(new MouseEvent(MouseEvent.CLICK, true, false, _local_5.x, _local_5.y));
            };
        }


    }
}//package liteAssets.mobile

