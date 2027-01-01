// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.mobile.QtyStepper

package liteAssets.mobile
{
    import flash.display.DisplayObjectContainer;
    import flash.utils.Timer;
    import flash.display.Stage;
    import flash.geom.Rectangle;
    import flash.display.DisplayObject;
    import flash.display.SimpleButton;
    import flash.display.BitmapData;
    import flash.geom.Matrix;
    import flash.events.MouseEvent;
    import flash.events.TimerEvent;
    import flash.events.Event;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import flash.utils.*;

    public class QtyStepper 
    {

        private static const IN:Number = 7;
        private static const HOLD:int = 400;
        private static const FIRST:int = 150;
        private static const FLOOR:int = 35;
        private static const ACCEL:Number = 0.85;
        private static const DESK_W:int = 22;
        private static const DESK_MAX:int = 30;
        private static const DESK_GAP:int = 2;
        private static const REACH_L:Number = 5;
        private static const REACH_R:Number = 11;
        private static const HIT_L:Number = 26;
        private static const HIT_R:Number = 15;
        private static const MOB_MAX:int = 30;
        private static const GAP:int = 3;
        private static var faces:Array;

        private var host:DisplayObjectContainer;
        private var onStep:Function;
        private var onMax:Function;
        private var minusB:QtyStepButton;
        private var plusB:QtyStepButton;
        private var maxB:QtyStepButton;
        private var repeat:Timer;
        private var dir:int = 0;
        private var held:QtyStepButton;
        private var st:Stage;
        private var lim:Rectangle;
        private var _midX:Number = 0;
        private var _visible:Boolean = true;

        public function QtyStepper(_arg_1:DisplayObjectContainer, _arg_2:Function, _arg_3:Function)
        {
            this.host = _arg_1;
            this.onStep = _arg_2;
            this.onMax = _arg_3;
            capture(_arg_1.parent);
            var _local_4:DisplayObject = _arg_1.getChildByName("t1");
            var _local_5:DisplayObject = _arg_1.getChildByName("bar");
            var _local_6:DisplayObject = _arg_1.getChildByName("handle");
            var _local_7:DisplayObject = boxOf(_arg_1, _local_4);
            var _local_8:Rectangle = ((_local_7 != null) ? _local_7.getBounds(_arg_1) : _local_4.getBounds(_arg_1));
            if (Mobile.active)
            {
                this.bracket(_local_8, _local_7, _local_4, _arg_1.getChildByName("t2"), _local_5, _local_6);
            }
            else
            {
                this.row(_local_8);
            };
            var _local_9:Number = Math.min(this.minusB.x, _local_5.x);
            var _local_10:Number = Math.max((this.plusB.x + this.plusB.w), (this.maxB.x + this.maxB.w), (_local_5.x + _local_5.width));
            this._midX = ((_local_9 + _local_10) / 2);
            this.minusB.addEventListener(MouseEvent.MOUSE_DOWN, this.onDown, false, 0, true);
            this.plusB.addEventListener(MouseEvent.MOUSE_DOWN, this.onDown, false, 0, true);
            this.maxB.addEventListener(MouseEvent.CLICK, this.onMaxClick, false, 0, true);
            this.minusB.addEventListener(Event.REMOVED_FROM_STAGE, this.onRemoved, false, 0, true);
            this.repeat = new Timer(HOLD, 0);
            this.repeat.addEventListener(TimerEvent.TIMER, this.onTick, false, 0, true);
        }

        private static function boxOf(_arg_1:DisplayObjectContainer, _arg_2:DisplayObject):DisplayObject
        {
            var _local_6:DisplayObject;
            var _local_3:Number = (_arg_2.x + (_arg_2.width / 2));
            var _local_4:Number = (_arg_2.y + (_arg_2.height / 2));
            var _local_5:int;
            while (_local_5 < _arg_1.numChildren)
            {
                _local_6 = _arg_1.getChildAt(_local_5);
                if (((_local_6 is Shape) && (_local_6.getBounds(_arg_1).contains(_local_3, _local_4))))
                {
                    return (_local_6);
                };
                _local_5++;
            };
            return (null);
        }

        private static function capture(_arg_1:DisplayObjectContainer):void
        {
            var _local_3:DisplayObjectContainer;
            var _local_4:SimpleButton;
            var _local_5:Rectangle;
            var _local_6:BitmapData;
            if (((!(faces == null)) || (_arg_1 == null)))
            {
                return;
            };
            var _local_2:int;
            for (;_local_2 < _arg_1.numChildren;_local_2++)
            {
                _local_3 = (_arg_1.getChildAt(_local_2) as DisplayObjectContainer);
                if (!((_local_3 == null) || (!(_local_3.getChildByName("btn1") is SimpleButton))))
                {
                    _local_4 = (_local_3.getChildByName("btn2") as SimpleButton);
                    if (!((_local_4 == null) || (_local_4.upState == null)))
                    {
                        try
                        {
                            _local_5 = _local_4.upState.getBounds(_local_4.upState);
                            if (((_local_5.width < ((IN * 2) + 4)) || (_local_5.height < ((IN * 2) + 4)))) continue;
                            _local_6 = snap(_local_4.upState, _local_5);
                            if (_local_6 == null) continue;
                            faces = [_local_6, clip(snap(_local_4.overState, _local_5), _local_6), clip(snap(_local_4.downState, _local_5), _local_6)];
                            return;
                        }
                        catch(e:Error)
                        {
                        };
                    };
                };
            };
        }

        private static function clip(_arg_1:BitmapData, _arg_2:BitmapData):BitmapData
        {
            if ((((_arg_1 == null) || (!(_arg_1.width == _arg_2.width))) || (!(_arg_1.height == _arg_2.height))))
            {
                return (_arg_2);
            };
            _arg_1.copyChannel(_arg_2, _arg_2.rect, new Point(), BitmapDataChannel.ALPHA, BitmapDataChannel.ALPHA);
            return (_arg_1);
        }

        private static function snap(_arg_1:DisplayObject, _arg_2:Rectangle):BitmapData
        {
            if (_arg_1 == null)
            {
                return (null);
            };
            var _local_3:Number = NativeArt.K;
            var _local_4:BitmapData = new BitmapData(Math.ceil((_arg_2.width * _local_3)), Math.ceil((_arg_2.height * _local_3)), true, 0);
            _local_4.drawWithQuality(_arg_1, new Matrix(_local_3, 0, 0, _local_3, (-(_arg_2.x) * _local_3), (-(_arg_2.y) * _local_3)), null, null, null, true, StageQuality.HIGH);
            if (_local_4.getColorBoundsRect(0xFF000000, 0, false).isEmpty())
            {
                _local_4.dispose();
                return (null);
            };
            return (_local_4);
        }


        public function get midX():Number
        {
            return (this._midX);
        }

        public function get visible():Boolean
        {
            return (this._visible);
        }

        public function set visible(_arg_1:Boolean):void
        {
            this._visible = _arg_1;
            if (!_arg_1)
            {
                this.stop();
            };
            this.minusB.visible = _arg_1;
            this.plusB.visible = _arg_1;
            this.maxB.visible = _arg_1;
        }

        public function refresh(_arg_1:Boolean, _arg_2:Boolean, _arg_3:Boolean):void
        {
            this.minusB.enabled = _arg_1;
            this.plusB.enabled = _arg_2;
            this.maxB.enabled = _arg_3;
            if (((!(this.held == null)) && (!(this.held.enabled))))
            {
                this.stop();
            };
        }

        public function trim(_arg_1:Rectangle):Rectangle
        {
            return (((!(this.lim == null)) && (!(_arg_1 == null))) ? _arg_1.intersection(this.lim) : _arg_1);
        }

        public function destroy():void
        {
            var _local_3:QtyStepButton;
            this.stop();
            this.repeat.removeEventListener(TimerEvent.TIMER, this.onTick);
            this.minusB.removeEventListener(MouseEvent.MOUSE_DOWN, this.onDown);
            this.plusB.removeEventListener(MouseEvent.MOUSE_DOWN, this.onDown);
            this.maxB.removeEventListener(MouseEvent.CLICK, this.onMaxClick);
            this.minusB.removeEventListener(Event.REMOVED_FROM_STAGE, this.onRemoved);
            var _local_1:Array = [this.minusB, this.plusB, this.maxB];
            var _local_2:int;
            while (_local_2 < _local_1.length)
            {
                _local_3 = _local_1[_local_2];
                _local_3.destroy();
                if (_local_3.parent != null)
                {
                    _local_3.parent.removeChild(_local_3);
                };
                _local_2++;
            };
            this.onStep = null;
            this.onMax = null;
        }

        private function row(_arg_1:Rectangle):void
        {
            var _local_2:int = Math.round(_arg_1.height);
            var _local_3:Number = this.py(_arg_1.y);
            this.minusB = this.add(QtyStepButton.MINUS, DESK_W, _local_2, this.px(((_arg_1.x - DESK_GAP) - DESK_W)), _local_3);
            this.plusB = this.add(QtyStepButton.PLUS, DESK_W, _local_2, this.px((_arg_1.right + DESK_GAP)), _local_3);
            this.maxB = this.add(QtyStepButton.MAX, DESK_MAX, _local_2, (((this.plusB.x + DESK_W) + DESK_GAP) + 1), _local_3);
        }

        private function bracket(_arg_1:Rectangle, _arg_2:DisplayObject, _arg_3:DisplayObject, _arg_4:DisplayObject, _arg_5:DisplayObject, _arg_6:DisplayObject):void
        {
            var _local_23:Matrix;
            var _local_7:Rectangle = _arg_6.getBounds(this.host);
            var _local_8:Number = this.py((_arg_1.y - 1));
            var _local_9:int = Math.round((this.py((_local_7.bottom + 1)) - _local_8));
            var _local_10:Number = this.px((_arg_5.x - REACH_L));
            var _local_11:Number = this.px(((_arg_5.x + _arg_5.width) + REACH_R));
            var _local_12:Number = (_arg_5.x - HIT_L);
            var _local_13:Number = ((_arg_5.x + _arg_5.width) + HIT_R);
            var _local_14:int = int(Math.floor((((((_local_11 - _local_10) - _arg_1.width) - MOB_MAX) - (GAP * 3)) / 2)));
            this.minusB = this.add(QtyStepButton.MINUS, _local_14, _local_9, _local_10, _local_8);
            this.plusB = this.add(QtyStepButton.PLUS, _local_14, _local_9, (_local_11 - _local_14), _local_8);
            var _local_15:Number = Math.round((((this.minusB.x + _local_14) + GAP) - _arg_1.x));
            if (_arg_2 != null)
            {
                _local_23 = _arg_2.transform.matrix;
                _local_23.tx = (_local_23.tx + _local_15);
                _arg_2.transform.matrix = _local_23;
            };
            _arg_3.x = (_arg_3.x + _local_15);
            if (_arg_4 != null)
            {
                _arg_4.x = (_arg_4.x + _local_15);
            };
            _arg_1.x = (_arg_1.x + _local_15);
            var _local_16:Number = (this.plusB.x - GAP);
            var _local_17:Number = this.px((_arg_1.right + GAP));
            var _local_18:int = (Math.round(_arg_1.height) + 2);
            this.maxB = this.add(QtyStepButton.MAX, Math.round((_local_16 - _local_17)), _local_18, _local_17, this.py((_arg_1.y - 1)));
            _arg_5.x = _arg_1.x;
            _arg_5.width = (_local_16 - _arg_1.x);
            var _local_19:Number = (((this.maxB.y + _local_18) + _local_7.y) / 2);
            var _local_20:Number = (GAP / 2);
            var _local_21:Number = ((this.minusB.x + _local_14) + _local_20);
            var _local_22:Number = (this.plusB.x - _local_20);
            this.pad(this.minusB, new Rectangle(_local_12, (_local_8 - 4), (_local_21 - _local_12), (_local_9 + 6)));
            this.pad(this.plusB, new Rectangle(_local_22, (_local_8 - 4), (_local_13 - _local_22), (_local_9 + 6)));
            this.pad(this.maxB, new Rectangle((this.maxB.x - _local_20), (_local_8 - 4), (this.maxB.w + GAP), ((_local_19 - _local_8) + 4)));
            this.lim = new Rectangle(_local_21, _local_19, (_local_22 - _local_21), ((_local_7.bottom + 2) - _local_19));
        }

        private function add(_arg_1:int, _arg_2:int, _arg_3:int, _arg_4:Number, _arg_5:Number):QtyStepButton
        {
            var _local_6:QtyStepButton = new QtyStepButton(_arg_1, _arg_2, _arg_3, faces);
            _local_6.x = _arg_4;
            _local_6.y = _arg_5;
            this.host.addChild(_local_6);
            return (_local_6);
        }

        private function pad(_arg_1:QtyStepButton, _arg_2:Rectangle):void
        {
            TouchTargets.pad(_arg_1, 0, 0, _arg_2);
        }

        private function px(_arg_1:Number):Number
        {
            return (Math.round((this.host.x + _arg_1)) - this.host.x);
        }

        private function py(_arg_1:Number):Number
        {
            return (Math.round((this.host.y + _arg_1)) - this.host.y);
        }

        private function onDown(_arg_1:MouseEvent):void
        {
            var _local_2:QtyStepButton = (_arg_1.currentTarget as QtyStepButton);
            if ((((_local_2 == null) || (!(_local_2.enabled))) || (this.onStep == null)))
            {
                return;
            };
            this.stop();
            this.dir = ((_local_2 == this.minusB) ? -1 : 1);
            this.onStep(this.dir);
            if (((!(_local_2.enabled)) || (_local_2.stage == null)))
            {
                return;
            };
            this.held = _local_2;
            this.st = _local_2.stage;
            this.st.addEventListener(MouseEvent.MOUSE_UP, this.onUp, false, 0, true);
            _local_2.addEventListener(MouseEvent.ROLL_OUT, this.onUp, false, 0, true);
            this.repeat.reset();
            this.repeat.delay = HOLD;
            this.repeat.start();
        }

        private function onTick(_arg_1:TimerEvent):void
        {
            if ((((((this.held == null) || (!(this.held.enabled))) || (this.held.stage == null)) || (!(this._visible))) || (this.onStep == null)))
            {
                this.stop();
                return;
            };
            this.onStep(this.dir);
            this.repeat.delay = ((this.repeat.delay >= HOLD) ? FIRST : Math.max(FLOOR, Math.round((this.repeat.delay * ACCEL))));
        }

        private function onUp(_arg_1:MouseEvent):void
        {
            this.stop();
        }

        private function onRemoved(_arg_1:Event):void
        {
            this.stop();
        }

        private function onMaxClick(_arg_1:MouseEvent):void
        {
            if (((this.maxB.enabled) && (!(this.onMax == null))))
            {
                this.onMax();
            };
        }

        public function stop():void
        {
            this.repeat.stop();
            if (this.st != null)
            {
                this.st.removeEventListener(MouseEvent.MOUSE_UP, this.onUp);
                this.st = null;
            };
            if (this.held != null)
            {
                this.held.removeEventListener(MouseEvent.ROLL_OUT, this.onUp);
                this.held = null;
            };
        }


    }
}//package liteAssets.mobile

import flash.display.Sprite;
import flash.geom.ColorTransform;
import flash.display.Shape;
import flash.text.TextField;
import flash.display.Stage;
import flash.filters.GlowFilter;
import flash.display.Graphics;
import flash.events.MouseEvent;
import flash.geom.Matrix;
import flash.display.*;
import flash.geom.*;
import flash.events.*;
import liteAssets.mobile.*;
import liteAssets.draw.*;
import flash.filters.*;

class QtyStepButton extends Sprite 
{

    public static const MINUS:int = 0;
    public static const PLUS:int = 1;
    public static const MAX:int = 2;
    /*private*/ static const IN:Number = 7;
    /*private*/ static const IDENT:ColorTransform = new ColorTransform();
    /*private*/ static const LIT:ColorTransform = new ColorTransform(1, 1, 1, 1, 30, 30, 30);
    /*private*/ static const DARK:ColorTransform = new ColorTransform(0.55, 0.55, 0.55);

    public var w:int;
    public var h:int;
    /*private*/ var art:Array;
    /*private*/ var face:Shape;
    /*private*/ var mark:Shape;
    /*private*/ var tf:TextField;
    /*private*/ var _enabled:Boolean = true;
    /*private*/ var hover:Boolean = false;
    /*private*/ var down:Boolean = false;
    /*private*/ var shown:int = -1;
    /*private*/ var st:Stage;

    public function QtyStepButton(_arg_1:int, _arg_2:int, _arg_3:int, _arg_4:Array)
    {
        this.w = _arg_2;
        this.h = _arg_3;
        this.art = _arg_4;
        mouseChildren = false;
        buttonMode = true;
        useHandCursor = true;
        this.face = new Shape();
        addChild(this.face);
        var _local_5:GlowFilter = new GlowFilter(0, 0.75, 2, 2, 3, 1);
        if (_arg_1 == MAX)
        {
            this.tf = MailArt.tf((((_arg_3 >= 20) && (_arg_2 >= 32)) ? 12 : 11), 0xFFFFFF, true);
            this.tf.text = "Max";
            this.tf.filters = [_local_5];
            this.tf.x = Math.round(((_arg_2 - this.tf.width) / 2));
            this.tf.y = Math.round(((_arg_3 - this.tf.height) / 2));
            addChild(this.tf);
        }
        else
        {
            this.mark = new Shape();
            this.glyph(this.mark.graphics, (_arg_1 == PLUS));
            this.mark.filters = [_local_5];
            addChild(this.mark);
        };
        addEventListener(MouseEvent.ROLL_OVER, this.onOver, false, 0, true);
        addEventListener(MouseEvent.ROLL_OUT, this.onOut, false, 0, true);
        addEventListener(MouseEvent.MOUSE_DOWN, this.onDown, false, 0, true);
        this.redraw();
    }

    public function get enabled():Boolean
    {
        return (this._enabled);
    }

    public function set enabled(_arg_1:Boolean):void
    {
        if (_arg_1 == this._enabled)
        {
            return;
        };
        this._enabled = _arg_1;
        this.redraw();
    }

    public function destroy():void
    {
        this.endPress();
        removeEventListener(MouseEvent.ROLL_OVER, this.onOver);
        removeEventListener(MouseEvent.ROLL_OUT, this.onOut);
        removeEventListener(MouseEvent.MOUSE_DOWN, this.onDown);
    }

    /*private*/ function glyph(_arg_1:Graphics, _arg_2:Boolean):void
    {
        var _local_3:int = ((this.h >= 28) ? 3 : 2);
        if (((this.h - _local_3) & 0x01) != 0)
        {
            _local_3++;
        };
        var _local_4:int = Math.round((Math.min(this.w, this.h) * 0.45));
        if (((this.w - _local_4) & 0x01) != 0)
        {
            _local_4++;
        };
        _arg_1.beginFill(0xFFFFFF);
        _arg_1.drawRect(((this.w - _local_4) / 2), ((this.h - _local_3) / 2), _local_4, _local_3);
        if (_arg_2)
        {
            _arg_1.drawRect(((this.w - _local_3) / 2), ((this.h - _local_4) / 2), _local_3, ((_local_4 - _local_3) / 2));
            _arg_1.drawRect(((this.w - _local_3) / 2), ((this.h + _local_3) / 2), _local_3, ((_local_4 - _local_3) / 2));
        };
        _arg_1.endFill();
    }

    /*private*/ function onOver(_arg_1:MouseEvent):void
    {
        this.hover = true;
        this.redraw();
    }

    /*private*/ function onOut(_arg_1:MouseEvent):void
    {
        this.hover = false;
        this.redraw();
    }

    /*private*/ function onDown(_arg_1:MouseEvent):void
    {
        if (stage == null)
        {
            return;
        };
        this.endPress();
        this.hover = true;
        this.down = true;
        this.st = stage;
        this.st.addEventListener(MouseEvent.MOUSE_UP, this.onUp, false, 0, true);
        this.redraw();
    }

    /*private*/ function onUp(_arg_1:MouseEvent):void
    {
        this.endPress();
        if (Mobile.active)
        {
            this.hover = false;
        };
        this.redraw();
    }

    /*private*/ function endPress():void
    {
        if (this.st != null)
        {
            this.st.removeEventListener(MouseEvent.MOUSE_UP, this.onUp);
            this.st = null;
        };
        this.down = false;
    }

    /*private*/ function redraw():void
    {
        var _local_1:int;
        if (((this._enabled) && (this.hover)))
        {
            _local_1 = ((this.down) ? 2 : ((Mobile.active) ? 0 : 1));
        };
        this.paint(_local_1);
        alpha = ((this._enabled) ? 1 : 0.4);
        buttonMode = this._enabled;
        useHandCursor = this._enabled;
    }

    /*private*/ function paint(_arg_1:int):void
    {
        if (_arg_1 == this.shown)
        {
            return;
        };
        this.shown = _arg_1;
        var _local_2:Graphics = this.face.graphics;
        _local_2.clear();
        if (this.art != null)
        {
            NativeArt.slice(_local_2, this.art[_arg_1], this.w, this.h, IN, IN, IN, IN, Math.min(1, ((this.w - 2) / (IN * 2)), ((this.h - 2) / (IN * 2))));
            return;
        };
        var _local_3:Matrix = new Matrix();
        _local_3.createGradientBox(this.w, this.h, (Math.PI / 2), 0, 0);
        _local_2.beginGradientFill(GradientType.LINEAR, [16048765, 11958807, 8803607], [1, 1, 1], [0, 128, 0xFF], _local_3);
        _local_2.drawRoundRect(0, 0, this.w, this.h, 8, 8);
        _local_2.endFill();
        _local_3.createGradientBox((this.w - 4), (this.h - 4), (Math.PI / 2), 2, 2);
        _local_2.beginGradientFill(GradientType.LINEAR, [0x660000, 0x660000, 0x990000, 0x990000], [1, 1, 1, 1], [0, 127, 128, 0xFF], _local_3);
        _local_2.drawRoundRect(2, 2, (this.w - 4), (this.h - 4), 6, 6);
        _local_2.endFill();
        _local_2.beginFill(16743001, 0.55);
        _local_2.drawRoundRect(4, 3, (this.w - 8), Math.max(2, Math.round((this.h * 0.1))), 3, 3);
        _local_2.endFill();
        this.face.transform.colorTransform = ((_arg_1 == 1) ? LIT : ((_arg_1 == 2) ? DARK : IDENT));
    }


}


