// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.mobile.TouchSlider

package liteAssets.mobile
{
    import flash.display.Sprite;
    import flash.display.Shape;
    import flash.display.Graphics;
    import flash.display.DisplayObject;
    import flash.geom.Rectangle;
    import flash.geom.Matrix;
    import flash.geom.Point;
    import flash.events.MouseEvent;
    import flash.events.Event;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import flash.filters.*;

    public class TouchSlider extends Sprite 
    {

        public static const TRACK_W:Number = 190;
        public static const TRACK_H:Number = 8;
        public static const THUMB:Number = 20;

        private var hit:Sprite = new Sprite();
        private var track:Shape = new Shape();
        private var fill:Shape = new Shape();
        private var thumb:Sprite = new Sprite();
        private var val:Number = 0;
        private var dragging:Boolean = false;

        public function TouchSlider()
        {
            var _local_1:Number = ((Mobile.active) ? Mobile.touchPx(9) : 24);
            this.hit.graphics.beginFill(0, 0);
            this.hit.graphics.drawRect((-(THUMB) / 2), (-(_local_1) / 2), (TRACK_W + THUMB), _local_1);
            this.hit.graphics.endFill();
            this.drawTrack();
            this.thumb.mouseEnabled = false;
            this.thumb.mouseChildren = false;
            this.buildThumb();
            this.thumb.filters = [new DropShadowFilter(1, 90, 0, 0.6, 3, 3, 1, 1)];
            addChild(this.hit);
            addChild(this.track);
            addChild(this.fill);
            addChild(this.thumb);
            buttonMode = true;
            useHandCursor = true;
            addEventListener(MouseEvent.MOUSE_DOWN, this.onDown, false, 0, true);
            addEventListener(MouseEvent.MOUSE_WHEEL, this.onWheel, false, 0, true);
            addEventListener(Event.REMOVED_FROM_STAGE, this.onRemoved, false, 0, true);
            this.redraw();
        }

        private function drawTrack():void
        {
            var _local_1:Graphics = this.track.graphics;
            _local_1.lineStyle(1, 0x3A3A3A, 1, true);
            _local_1.beginFill(855309, 1);
            _local_1.drawRoundRect(0, (-(TRACK_H) / 2), TRACK_W, TRACK_H, TRACK_H, TRACK_H);
            _local_1.endFill();
            this.track.filters = [new DropShadowFilter(1, 90, 0, 0.6, 2, 2, 1, 1, true)];
        }

        private function buildThumb():void
        {
            var knob:DisplayObject;
            var q:* = undefined;
            var kb:Rectangle;
            knob = null;
            try
            {
                q = new LPFFrameQtySelector();
                knob = q.handle;
            }
            catch(e:Error)
            {
                knob = null;
            };
            if ((((!(knob == null)) && (knob.width > 0)) && (knob.height > 0)))
            {
                kb = knob.getBounds(knob);
                if (((kb.height < 14) || (kb.height > 30)))
                {
                    knob.scaleX = (knob.scaleY = (22 / kb.height));
                };
                this.thumb.addChild(knob);
                if ((knob is MovieClip))
                {
                    MovieClip(knob).stop();
                    MovieClip(knob).mouseEnabled = false;
                    MovieClip(knob).mouseChildren = false;
                };
                knob.x = Math.round((-(kb.x + (kb.width / 2)) * knob.scaleX));
                knob.y = Math.round((-(kb.y + (kb.height / 2)) * knob.scaleY));
                return;
            };
            var r:Number = (THUMB / 2);
            var g:Graphics = this.thumb.graphics;
            var outer:Matrix = new Matrix();
            outer.createGradientBox(THUMB, THUMB, (Math.PI / 2), -(r), -(r));
            g.lineStyle(1, 9071162, 1, true);
            g.beginGradientFill(GradientType.LINEAR, [16048765, 11958807], [1, 1], [0, 0xFF], outer);
            g.drawCircle(0, 0, (r - 0.5));
            g.endFill();
            var inner:Matrix = new Matrix();
            inner.createGradientBox(10, 10, (Math.PI / 2), -5, -5);
            g.lineStyle();
            g.beginGradientFill(GradientType.LINEAR, [11958807, 16048765], [1, 1], [0, 0xFF], inner);
            g.drawCircle(0, 0, 5);
            g.endFill();
        }

        public function get value():Number
        {
            return (this.val);
        }

        public function set value(_arg_1:Number):void
        {
            this.val = this.clamp(_arg_1);
            this.redraw();
        }

        private function clamp(_arg_1:Number):Number
        {
            return (Math.max(0, Math.min(100, Math.round(_arg_1))));
        }

        private function redraw():void
        {
            var _local_3:Matrix;
            var _local_1:Number = Math.round(((TRACK_W * this.val) / 100));
            var _local_2:Graphics = this.fill.graphics;
            _local_2.clear();
            if (_local_1 > 0)
            {
                _local_3 = new Matrix();
                _local_3.createGradientBox(_local_1, TRACK_H, (Math.PI / 2), 0, (-(TRACK_H) / 2));
                _local_2.beginGradientFill(GradientType.LINEAR, [0x880000, 0xD80000, 0x880000], [1, 1, 1], [0, 127, 0xFF], _local_3);
                _local_2.drawRoundRect(0, (-(TRACK_H) / 2), _local_1, TRACK_H, TRACK_H, TRACK_H);
                _local_2.endFill();
                if (_local_1 > 6)
                {
                    _local_2.beginFill(13145646, 0.85);
                    _local_2.drawRect(3, ((-(TRACK_H) / 2) + 1), (_local_1 - 6), 1);
                    _local_2.endFill();
                };
            };
            this.thumb.x = _local_1;
        }

        private function setFromStage(_arg_1:Number, _arg_2:Number):void
        {
            var _local_3:Point = globalToLocal(new Point(_arg_1, _arg_2));
            var _local_4:Number = this.clamp(((_local_3.x / TRACK_W) * 100));
            if (_local_4 == this.val)
            {
                return;
            };
            this.val = _local_4;
            this.redraw();
            dispatchEvent(new Event(Event.CHANGE));
        }

        private function onDown(_arg_1:MouseEvent):void
        {
            if (stage == null)
            {
                return;
            };
            this.endDrag();
            this.dragging = true;
            this.thumb.scaleX = (this.thumb.scaleY = 1.1);
            stage.addEventListener(MouseEvent.MOUSE_MOVE, this.onMove, false, 0, true);
            stage.addEventListener(MouseEvent.MOUSE_UP, this.onUp, false, 0, true);
            this.setFromStage(_arg_1.stageX, _arg_1.stageY);
        }

        private function onMove(_arg_1:MouseEvent):void
        {
            this.setFromStage(_arg_1.stageX, _arg_1.stageY);
        }

        private function onUp(_arg_1:MouseEvent):void
        {
            this.setFromStage(_arg_1.stageX, _arg_1.stageY);
            this.endDrag();
            dispatchEvent(new Event(Event.COMPLETE));
        }

        private function endDrag():void
        {
            this.dragging = false;
            this.thumb.scaleX = (this.thumb.scaleY = 1);
            if (stage == null)
            {
                return;
            };
            stage.removeEventListener(MouseEvent.MOUSE_MOVE, this.onMove);
            stage.removeEventListener(MouseEvent.MOUSE_UP, this.onUp);
        }

        private function onWheel(_arg_1:MouseEvent):void
        {
            if (_arg_1.delta == 0)
            {
                return;
            };
            var _local_2:Number = this.clamp((this.val + ((_arg_1.delta > 0) ? 5 : -5)));
            if (_local_2 == this.val)
            {
                return;
            };
            this.val = _local_2;
            this.redraw();
            dispatchEvent(new Event(Event.CHANGE));
            dispatchEvent(new Event(Event.COMPLETE));
        }

        private function onRemoved(_arg_1:Event):void
        {
            if (this.dragging)
            {
                this.endDrag();
            };
        }


    }
}//package liteAssets.mobile

