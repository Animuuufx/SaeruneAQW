// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.draw.HudDrag

package liteAssets.draw
{
    import flash.display.Sprite;
    import flash.display.MovieClip;
    import flash.display.InteractiveObject;
    import flash.display.Shape;
    import flash.text.TextField;
    import flash.display.Stage;
    import flash.geom.Rectangle;
    import flash.events.MouseEvent;
    import flash.display.DisplayObjectContainer;
    import flash.events.Event;
    import flash.display.Graphics;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import flash.text.*;
    import flash.filters.*;

    public class HudDrag 
    {

        private static const STAGE_W:int = 960;
        private static const THRESHOLD_SQ:int = 16;
        private static const CAP_H:int = 13;

        private var t:Sprite;
        private var r:MovieClip;
        private var key:String;
        private var hit:InteractiveObject;
        private var bd:Sprite;
        private var bg:Shape;
        private var cap:TextField;
        private var pad:int;
        private var boundsFn:Function;
        private var maxY:int;
        private var st:Stage;
        private var dragging:Boolean = false;
        private var dragged:Boolean = false;
        private var polling:Boolean = false;
        private var sx:Number = 0;
        private var sy:Number = 0;
        private var ox:Number = 0;
        private var oy:Number = 0;
        private var rect:Rectangle = new Rectangle();
        private var kidsOff:Boolean = false;
        private var kidsWas:Boolean = true;

        public function HudDrag(_arg_1:Sprite, _arg_2:MovieClip, _arg_3:String, _arg_4:Object=null)
        {
            if (_arg_4 == null)
            {
                _arg_4 = {};
            };
            this.t = _arg_1;
            this.r = _arg_2;
            this.key = _arg_3;
            this.pad = ((_arg_4.padding != null) ? int(_arg_4.padding) : 6);
            this.boundsFn = (_arg_4.measure as Function);
            this.maxY = ((_arg_4.bottom != null) ? int(_arg_4.bottom) : 550);
            this.hit = ((_arg_4.handle != null) ? (_arg_4.handle as InteractiveObject) : _arg_1);
            if (_arg_4.backdrop)
            {
                this.bd = new Sprite();
                this.bd.mouseChildren = false;
                this.bd.addEventListener(MouseEvent.MOUSE_DOWN, this.onDown, false, 0, true);
                this.bg = new Shape();
                this.bd.addChild(this.bg);
                if (_arg_4.caption != null)
                {
                    this.cap = new TextField();
                    this.cap.embedFonts = MailArt.embedded();
                    if (this.cap.embedFonts)
                    {
                        this.cap.antiAliasType = AntiAliasType.ADVANCED;
                    };
                    this.cap.defaultTextFormat = MailArt.fmt(9, 15255671, true);
                    this.cap.autoSize = TextFieldAutoSize.LEFT;
                    this.cap.selectable = false;
                    this.cap.mouseEnabled = false;
                    this.cap.filters = [new GlowFilter(0, 1, 3, 3, 6, 1)];
                    this.cap.text = String(_arg_4.caption);
                    MailArt.cover(this.cap);
                    this.bd.addChild(this.cap);
                };
                this.t.addEventListener(MouseEvent.ROLL_OVER, this.onOver, false, 0, true);
            };
            this.hit.addEventListener(MouseEvent.MOUSE_DOWN, this.onDown, false, 0, true);
            this.hit.addEventListener(MouseEvent.CLICK, this.onClickCapture, true, 0, true);
            this.restore();
        }

        public function restore():void
        {
            var _local_1:Object;
            if (this.t == null)
            {
                return;
            };
            try
            {
                _local_1 = this.r.litePreference.data[this.key];
                if (((!(_local_1 == null)) && (!(_local_1.x == null))))
                {
                    this.t.x = int(_local_1.x);
                    this.t.y = int(_local_1.y);
                };
            }
            catch(e:Error)
            {
            };
            this.clamp();
        }

        public function reset(_arg_1:Number, _arg_2:Number):void
        {
            if (this.t == null)
            {
                return;
            };
            try
            {
                this.r.litePreference.data[this.key] = null;
                this.r.litePreference.flush();
            }
            catch(e:Error)
            {
            };
            this.t.x = _arg_1;
            this.t.y = _arg_2;
            this.clamp();
            this.refresh();
        }

        public function refresh():void
        {
            if (((!(this.bd == null)) && (!(this.bd.parent == null))))
            {
                this.draw();
            };
        }

        public function detach():void
        {
            this.stopPress();
            if (this.hit != null)
            {
                this.hit.removeEventListener(MouseEvent.MOUSE_DOWN, this.onDown);
                this.hit.removeEventListener(MouseEvent.CLICK, this.onClickCapture, true);
            };
            if (this.bd != null)
            {
                this.hideBackdrop();
                this.bd.removeEventListener(MouseEvent.MOUSE_DOWN, this.onDown);
                if (this.t != null)
                {
                    this.t.removeEventListener(MouseEvent.ROLL_OVER, this.onOver);
                };
                this.bd = null;
                this.bg = null;
                this.cap = null;
            };
            this.t = null;
            this.r = null;
            this.hit = null;
            this.boundsFn = null;
        }

        public function clamp():void
        {
            if (((this.t == null) || (this.t.parent == null)))
            {
                return;
            };
            var _local_1:Rectangle = this.bounds();
            if ((((_local_1 == null) || (_local_1.width <= 0)) || (_local_1.height <= 0)))
            {
                return;
            };
            var _local_2:Number = 0;
            var _local_3:Number = 0;
            if (_local_1.right > STAGE_W)
            {
                _local_2 = (STAGE_W - _local_1.right);
            };
            if (_local_1.bottom > this.maxY)
            {
                _local_3 = (this.maxY - _local_1.bottom);
            };
            if ((_local_1.left + _local_2) < 0)
            {
                _local_2 = -(_local_1.left);
            };
            if ((_local_1.top + _local_3) < 0)
            {
                _local_3 = -(_local_1.top);
            };
            this.t.x = (this.t.x + _local_2);
            this.t.y = (this.t.y + _local_3);
        }

        private function bounds():Rectangle
        {
            return ((this.boundsFn != null) ? (this.boundsFn(this.t.parent) as Rectangle) : this.t.getBounds(this.t.parent));
        }

        private function save():void
        {
            try
            {
                this.r.litePreference.data[this.key] = {
                    "x":int(this.t.x),
                    "y":int(this.t.y)
                };
                this.r.litePreference.flush();
            }
            catch(e:Error)
            {
            };
        }

        private function onDown(_arg_1:MouseEvent):void
        {
            if (((this.t == null) || (this.t.stage == null)))
            {
                return;
            };
            this.stopPress();
            this.st = this.t.stage;
            this.dragging = false;
            this.dragged = false;
            this.sx = _arg_1.stageX;
            this.sy = _arg_1.stageY;
            this.ox = this.t.x;
            this.oy = this.t.y;
            this.st.addEventListener(MouseEvent.MOUSE_MOVE, this.onMove, false, 0, true);
            this.st.addEventListener(MouseEvent.MOUSE_UP, this.onUp, false, 0, true);
        }

        private function onMove(_arg_1:MouseEvent):void
        {
            if (this.t == null)
            {
                this.stopPress();
                return;
            };
            var _local_2:Number = (_arg_1.stageX - this.sx);
            var _local_3:Number = (_arg_1.stageY - this.sy);
            if (!this.dragging)
            {
                if (((_local_2 * _local_2) + (_local_3 * _local_3)) < THRESHOLD_SQ)
                {
                    return;
                };
                this.dragging = true;
                this.kidsWas = this.t.mouseChildren;
                this.kidsOff = true;
                this.t.mouseChildren = false;
                if ((((!(this.r == null)) && (!(this.r.ui == null))) && (!(this.r.ui.ToolTip == null))))
                {
                    this.r.ui.ToolTip.close();
                };
            };
            this.t.x = Math.round((this.ox + _local_2));
            this.t.y = Math.round((this.oy + _local_3));
            this.clamp();
            this.refresh();
            _arg_1.updateAfterEvent();
        }

        private function onUp(_arg_1:MouseEvent):void
        {
            this.stopPress();
            if (this.dragging)
            {
                this.dragging = false;
                this.dragged = true;
                this.save();
            };
        }

        private function stopPress():void
        {
            if (this.kidsOff)
            {
                this.kidsOff = false;
                if (this.t != null)
                {
                    this.t.mouseChildren = this.kidsWas;
                };
            };
            if (this.st != null)
            {
                this.st.removeEventListener(MouseEvent.MOUSE_MOVE, this.onMove);
                this.st.removeEventListener(MouseEvent.MOUSE_UP, this.onUp);
                this.st = null;
            };
        }

        private function onClickCapture(_arg_1:MouseEvent):void
        {
            if (!this.dragged)
            {
                return;
            };
            this.dragged = false;
            _arg_1.stopImmediatePropagation();
        }

        private function onOver(_arg_1:MouseEvent):void
        {
            if (((((this.bd == null) || (this.t == null)) || (this.t.parent == null)) || (!(this.t.visible))))
            {
                return;
            };
            var _local_2:DisplayObjectContainer = this.t.parent;
            if (this.bd.parent != null)
            {
                this.bd.parent.removeChild(this.bd);
            };
            _local_2.addChildAt(this.bd, _local_2.getChildIndex(this.t));
            this.draw();
            if (!this.polling)
            {
                this.polling = true;
                this.bd.addEventListener(Event.ENTER_FRAME, this.onPoll, false, 0, true);
            };
        }

        private function onPoll(_arg_1:Event):void
        {
            if (((((this.t == null) || (this.t.stage == null)) || (this.t.parent == null)) || (!(this.t.visible))))
            {
                this.hideBackdrop();
                return;
            };
            if (this.st != null)
            {
                return;
            };
            if (!this.rect.contains(this.t.parent.mouseX, this.t.parent.mouseY))
            {
                this.hideBackdrop();
            };
        }

        private function hideBackdrop():void
        {
            if (this.bd == null)
            {
                return;
            };
            if (this.polling)
            {
                this.polling = false;
                this.bd.removeEventListener(Event.ENTER_FRAME, this.onPoll);
            };
            this.bg.graphics.clear();
            if (this.bd.parent != null)
            {
                this.bd.parent.removeChild(this.bd);
            };
        }

        private function draw():void
        {
            var _local_1:Rectangle = this.bounds();
            var _local_2:Graphics = this.bg.graphics;
            _local_2.clear();
            if ((((_local_1 == null) || (_local_1.width <= 0)) || (_local_1.height <= 0)))
            {
                this.rect.setEmpty();
                if (this.cap != null)
                {
                    this.cap.visible = false;
                };
                return;
            };
            var _local_3:int = ((this.cap != null) ? CAP_H : 0);
            this.rect.x = (_local_1.x - this.pad);
            this.rect.y = ((_local_1.y - this.pad) - _local_3);
            this.rect.width = (_local_1.width + (this.pad * 2));
            this.rect.height = ((_local_1.height + (this.pad * 2)) + _local_3);
            _local_2.beginFill(0, 0.5);
            _local_2.drawRoundRect(this.rect.x, this.rect.y, this.rect.width, this.rect.height, 10, 10);
            _local_2.endFill();
            if (this.cap != null)
            {
                this.cap.visible = true;
                this.cap.x = (this.rect.x + 4);
                this.cap.y = (this.rect.y + 2);
            };
        }


    }
}//package liteAssets.draw

