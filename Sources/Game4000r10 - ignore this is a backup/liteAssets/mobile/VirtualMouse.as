// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.mobile.VirtualMouse

package liteAssets.mobile
{
    import flash.display.Sprite;
    import flash.filters.DropShadowFilter;
    import flash.display.MovieClip;
    import flash.display.DisplayObject;
    import flash.display.Stage;
    import flash.geom.Point;
    import flash.display.InteractiveObject;
    import flash.display.SimpleButton;
    import flash.utils.Timer;
    import flash.display.Graphics;
    import flash.geom.Matrix;
    import flash.events.MouseEvent;
    import flash.events.FocusEvent;
    import flash.events.Event;
    import flash.text.TextField;
    import flash.utils.Dictionary;
    import flash.display.DisplayObjectContainer;
    import flash.events.TimerEvent;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import flash.text.*;
    import flash.utils.*;
    import flash.filters.*;

    public class VirtualMouse extends Sprite 
    {

        public static const MINIMIZE:String = "vmMinimize";
        private static const STAGE_W:int = 960;
        private static const STAGE_H:int = 550;
        private static const LIMIT_Y:int = 500;
        private static const HOME_Y:int = 482;
        private static const CHAT_R:int = 372;
        private static const HOME_GAP:int = 8;
        private static const TAP_MS:int = 200;
        private static const TAP_DIST_SQ:int = 64;
        private static const PICK_MS:int = 30;
        private static const WHEEL_PX:Number = 12;
        private static const WHEEL_MAX:int = 8;
        private static const G_MIN:Number = 1;
        private static const G_MAX:Number = 3.2;
        private static const V0:Number = 25;
        private static const V1:Number = 250;
        private static const FADE:Number = 0.35;
        private static const DIM:Number = 0.4;
        private static const WALK_AREA:String = "btnWalkingArea";
        private static const ARROW:Array = [0, 0, 0, 16.5, 4.2, 12.6, 7.2, 18.6, 9.6, 17.5, 6.7, 11.6, 11.8, 11.6];
        private static const SHADOW:DropShadowFilter = new DropShadowFilter(2, 60, 0, 0.45, 4, 4, 1, 2);
        private static const INK:uint = 2759178;
        private static const RIM:uint = 13145646;
        private static const RIM_ON:uint = 10119710;
        private static const BODY:Array = [0xFFFFFF, 15919317];
        private static const BODY_ON:Array = [16773828, 15778378];

        private var g:MovieClip;
        private var skipObj:DisplayObject;
        private var homeL:int;
        private var homeR:int;
        private var st:Stage;
        private var panel:Trackpad;
        private var arrow:Sprite;
        private var opened:Boolean = false;
        private var faded:Boolean = false;
        private var mini:Boolean = false;
        private var k:Number = 4.4;
        private var cx:Number = 480;
        private var cy:Number = 275;
        private var hot:Point = new Point((STAGE_W / 2), (STAGE_H / 2));
        private var busy:int = 0;
        private var part:String;
        private var gx0:Number = 0;
        private var gy0:Number = 0;
        private var lx:Number = 0;
        private var ly:Number = 0;
        private var gt0:int = 0;
        private var lt:int = 0;
        private var moved:Boolean = false;
        private var vs:Number = 0;
        private var acc:Number = 0;
        private var ox:Number = 0;
        private var oy:Number = 0;
        private var pickT:int = -1000;
        private var moveT:InteractiveObject;
        private var hoverT:InteractiveObject;
        private var chain:Array = [];
        private var held:Boolean = false;
        private var holdT:InteractiveObject;
        private var holdWalk:Boolean = false;
        private var lpOff:Boolean = false;
        private var sbBtn:SimpleButton;
        private var sbUp:DisplayObject;
        private var sbSet:DisplayObject;
        private var tipTimer:Timer;
        private var overT:int = 0;
        private var realT:int = 0;
        private var tipMine:Boolean = false;
        private var lastUpdate:int;

        public function VirtualMouse(_arg_1:MovieClip, _arg_2:DisplayObject, _arg_3:int, _arg_4:int)
        {
            this.g = _arg_1;
            this.skipObj = _arg_2;
            this.homeL = _arg_3;
            this.homeR = _arg_4;
            mouseEnabled = false;
            tabEnabled = false;
            tabChildren = false;
            this.arrow = new Sprite();
            this.arrow.mouseEnabled = false;
            this.arrow.mouseChildren = false;
            this.arrow.filters = [SHADOW];
            addChild(this.arrow);
        }

        private static function poly(_arg_1:Graphics, _arg_2:Array):void
        {
            _arg_1.moveTo(_arg_2[0], _arg_2[1]);
            var _local_3:int = 2;
            while (_local_3 < _arg_2.length)
            {
                _arg_1.lineTo(_arg_2[_local_3], _arg_2[(_local_3 + 1)]);
                _local_3 = (_local_3 + 2);
            };
            _arg_1.lineTo(_arg_2[0], _arg_2[1]);
        }


        public function get isOpen():Boolean
        {
            return (this.opened);
        }

        public function get pos():Object
        {
            return ((this.panel != null) ? {
    "x":int(this.panel.x),
    "y":int(this.panel.y)
} : null);
        }

        public function get minimized():Boolean
        {
            return (this.mini);
        }

        public function set minimized(_arg_1:Boolean):void
        {
            this.applyMin(_arg_1, false);
        }

        public function open(_arg_1:Object, _arg_2:Boolean=false):void
        {
            if (((this.opened) || (this.g == null)))
            {
                return;
            };
            this.st = this.g.stage;
            if (this.st == null)
            {
                return;
            };
            this.k = (Mobile.touchPx(10) / 10);
            this.panel = new Trackpad(this.k);
            addChildAt(this.panel, getChildIndex(this.arrow));
            this.drawArrow();
            this.opened = true;
            this.mini = _arg_2;
            this.panel.setMinimized(this.mini, false);
            this.arrow.alpha = ((this.mini) ? DIM : 1);
            this.place(_arg_1);
            if (((((this.cx >= this.panel.x) && (this.cx <= (this.panel.x + this.panel.boxW))) && (this.cy >= this.panel.y)) && (this.cy <= (this.panel.y + this.panel.boxH))))
            {
                this.cx = int((this.panel.x + (this.panel.width / 2)));
                this.cy = Math.max(12, int((this.panel.y - 40)));
                this.hot.x = this.cx;
                this.hot.y = this.cy;
            };
            this.st.addChild(this);
            this.st.addEventListener(MouseEvent.MOUSE_DOWN, this.onRealDown, true, int.MAX_VALUE, true);
            this.st.addEventListener(MouseEvent.MOUSE_MOVE, this.onRealMove, true, int.MAX_VALUE, true);
            this.st.addEventListener(MouseEvent.MOUSE_MOVE, this.onRealMove, false, int.MAX_VALUE, true);
            this.st.addEventListener(MouseEvent.MOUSE_UP, this.onRealUp, true, int.MAX_VALUE, true);
            this.st.addEventListener(MouseEvent.MOUSE_UP, this.onRealUp, false, int.MAX_VALUE, true);
            this.st.addEventListener(MouseEvent.CLICK, this.onRealClick, true, int.MAX_VALUE, true);
            this.st.addEventListener(FocusEvent.MOUSE_FOCUS_CHANGE, this.onFocusChange, true, int.MAX_VALUE, true);
            this.st.addEventListener(Event.ADDED, this.onAdded, false, 0, true);
            this.st.addEventListener(Event.DEACTIVATE, this.onCancel, false, 0, true);
            this.hookTip(true);
            this.arrow.x = this.hot.x;
            this.arrow.y = this.hot.y;
            this.fade();
            this.refresh();
        }

        public function place(_arg_1:Object):void
        {
            var _local_2:int;
            var _local_3:int;
            if (this.panel == null)
            {
                return;
            };
            if ((((!(_arg_1 == null)) && (!(_arg_1.x == null))) && (!(_arg_1.y == null))))
            {
                this.panel.x = Number(_arg_1.x);
                this.panel.y = Number(_arg_1.y);
            }
            else
            {
                _local_2 = (Math.max(this.homeL, CHAT_R) + HOME_GAP);
                _local_3 = (this.homeR - HOME_GAP);
                this.panel.x = ((this.panel.boxW <= (_local_3 - _local_2)) ? Math.round((_local_2 + (((_local_3 - _local_2) - this.panel.boxW) / 2))) : (_local_3 - this.panel.boxW));
                this.panel.y = (HOME_Y - this.panel.fullH);
            };
            this.clampPanel();
            this.fade();
        }

        public function close():void
        {
            if (!this.opened)
            {
                return;
            };
            this.endGesture();
            if (this.held)
            {
                this.setHold(false, false);
            };
            this.setHover(null);
            this.sbRestore();
            if (this.tipMine)
            {
                this.closeTip();
            };
            this.opened = false;
            this.moveT = null;
            this.hookTip(false);
            if (this.st != null)
            {
                this.st.removeEventListener(MouseEvent.MOUSE_DOWN, this.onRealDown, true);
                this.st.removeEventListener(MouseEvent.MOUSE_MOVE, this.onRealMove, true);
                this.st.removeEventListener(MouseEvent.MOUSE_MOVE, this.onRealMove, false);
                this.st.removeEventListener(MouseEvent.MOUSE_UP, this.onRealUp, true);
                this.st.removeEventListener(MouseEvent.MOUSE_UP, this.onRealUp, false);
                this.st.removeEventListener(MouseEvent.CLICK, this.onRealClick, true);
                this.st.removeEventListener(FocusEvent.MOUSE_FOCUS_CHANGE, this.onFocusChange, true);
                this.st.removeEventListener(Event.ADDED, this.onAdded);
                this.st.removeEventListener(Event.DEACTIVATE, this.onCancel);
            };
            if (parent != null)
            {
                parent.removeChild(this);
            };
            if (this.panel != null)
            {
                removeChild(this.panel);
                this.panel = null;
            };
            this.faded = false;
        }

        public function destroy():void
        {
            this.close();
            this.g = null;
            this.skipObj = null;
            this.st = null;
        }

        private function applyMin(_arg_1:Boolean, _arg_2:Boolean):void
        {
            this.mini = _arg_1;
            this.arrow.alpha = ((_arg_1) ? DIM : 1);
            if (this.panel == null)
            {
                return;
            };
            if (_arg_1)
            {
                this.endGesture();
                if (this.held)
                {
                    this.setHold(false, false);
                };
                this.setHover(null);
                this.sbRestore();
                if (this.tipMine)
                {
                    this.closeTip();
                };
                this.moveT = null;
            };
            this.panel.setMinimized(_arg_1, _arg_2);
            this.clampPanel();
            this.fade();
        }

        private function clampPanel():void
        {
            this.panel.x = Math.round(Math.max(0, Math.min((STAGE_W - this.panel.boxW), this.panel.x)));
            this.panel.y = Math.round(Math.max(0, Math.min((LIMIT_Y - this.panel.boxH), this.panel.y)));
        }

        private function fade():void
        {
            if (this.panel == null)
            {
                return;
            };
            var _local_1:Boolean = ((((this.hot.x >= this.panel.x) && (this.hot.x <= (this.panel.x + this.panel.boxW))) && (this.hot.y >= this.panel.y)) && (this.hot.y <= (this.panel.y + this.panel.boxH)));
            if (_local_1 == this.faded)
            {
                return;
            };
            this.faded = _local_1;
            this.panel.alpha = ((_local_1) ? FADE : 1);
        }

        private function drawArrow():void
        {
            var _local_1:Graphics = this.arrow.graphics;
            _local_1.clear();
            var _local_2:Number = (Math.max(19, Math.min(34, Math.round((4.6 * this.k)))) / 18.6);
            var _local_3:int = Math.max(1, Math.round((_local_2 * 0.9)));
            var _local_4:int = Math.max(1, Math.round((_local_2 * 0.75)));
            var _local_5:Number = (((_local_4 % 2) == 1) ? 0.5 : 0);
            var _local_6:Array = [];
            var _local_7:int;
            while (_local_7 < ARROW.length)
            {
                _local_6.push((Math.round((ARROW[_local_7] * _local_2)) + _local_5));
                _local_7++;
            };
            _local_1.lineStyle((_local_4 + (_local_3 * 2)), INK, 1, true, LineScaleMode.NORMAL, CapsStyle.NONE, JointStyle.MITER, 3);
            _local_1.beginFill(INK);
            poly(_local_1, _local_6);
            _local_1.endFill();
            var _local_8:Matrix = new Matrix();
            _local_8.createGradientBox((12 * _local_2), (19 * _local_2), (Math.PI / 2), 0, 0);
            _local_1.lineStyle(_local_4, ((this.held) ? RIM_ON : RIM), 1, true, LineScaleMode.NORMAL, CapsStyle.NONE, JointStyle.MITER, 3);
            _local_1.beginGradientFill(GradientType.LINEAR, ((this.held) ? BODY_ON : BODY), [1, 1], [0, 0xFF], _local_8);
            poly(_local_1, _local_6);
            _local_1.endFill();
        }

        private function onRealDown(_arg_1:MouseEvent):void
        {
            if (this.busy > 0)
            {
                return;
            };
            if (this.part != null)
            {
                this.endGesture();
            };
            var _local_2:DisplayObject = (_arg_1.target as DisplayObject);
            if ((((this.panel == null) || (_local_2 == null)) || (!(this.panel.contains(_local_2)))))
            {
                this.realT = getTimer();
                return;
            };
            _arg_1.stopImmediatePropagation();
            this.part = this.panel.partOf(_local_2);
            this.gx0 = (this.lx = _arg_1.stageX);
            this.gy0 = (this.ly = _arg_1.stageY);
            this.gt0 = (this.lt = getTimer());
            this.moved = false;
            this.vs = 0;
            this.acc = 0;
            this.ox = this.panel.x;
            this.oy = this.panel.y;
            if (this.part == Trackpad.STRIP)
            {
                this.refresh();
            };
            this.panel.press(this.part, true);
        }

        private function onRealMove(_arg_1:MouseEvent):void
        {
            if (((this.busy > 0) || (this.part == null)))
            {
                return;
            };
            _arg_1.stopImmediatePropagation();
            var _local_2:Number = _arg_1.stageX;
            var _local_3:Number = _arg_1.stageY;
            var _local_4:int = getTimer();
            var _local_5:Number = (_local_2 - this.lx);
            var _local_6:Number = (_local_3 - this.ly);
            var _local_7:int = (_local_4 - this.lt);
            this.lx = _local_2;
            this.ly = _local_3;
            this.lt = _local_4;
            var _local_8:Number = (_local_2 - this.gx0);
            var _local_9:Number = (_local_3 - this.gy0);
            if (((!(this.moved)) && (((_local_8 * _local_8) + (_local_9 * _local_9)) >= TAP_DIST_SQ)))
            {
                this.moved = true;
            };
            if (this.part == Trackpad.PAD)
            {
                this.padMove(_local_5, _local_6, _local_7);
            }
            else
            {
                if (this.part == Trackpad.STRIP)
                {
                    this.stripMove(_local_6);
                }
                else
                {
                    if (this.part == Trackpad.GRIP)
                    {
                        if (this.moved)
                        {
                            this.panel.x = (this.ox + _local_8);
                            this.panel.y = (this.oy + _local_9);
                            this.clampPanel();
                            this.fade();
                        };
                    }
                    else
                    {
                        this.panel.press(this.part, (this.panel.partOf((_arg_1.target as DisplayObject)) == this.part));
                    };
                };
            };
            var _local_10:int = getTimer();
            if ((_local_10 - this.lastUpdate) >= 33)
            {
                this.lastUpdate = _local_10;
                _arg_1.updateAfterEvent();
            };
        }

        private function onRealUp(_arg_1:MouseEvent):void
        {
            if (((this.busy > 0) || (this.part == null)))
            {
                return;
            };
            _arg_1.stopImmediatePropagation();
            var _local_2:String = this.part;
            var _local_3:Boolean = ((!(this.moved)) && ((getTimer() - this.gt0) < TAP_MS));
            var _local_4:Boolean = this.moved;
            var _local_5:* = (this.panel.partOf((_arg_1.target as DisplayObject)) == _local_2);
            this.endGesture();
            if (_local_2 == Trackpad.PAD)
            {
                if (_local_3)
                {
                    this.primary();
                }
                else
                {
                    if (this.opened)
                    {
                        this.refresh();
                    };
                };
                return;
            };
            if (_local_2 == Trackpad.GRIP)
            {
                if (_local_4)
                {
                    dispatchEvent(new Event(Event.CHANGE));
                };
                return;
            };
            if (!_local_5)
            {
                return;
            };
            if (_local_2 == Trackpad.LEFT)
            {
                this.primary();
            }
            else
            {
                if (_local_2 == Trackpad.RIGHT)
                {
                    this.secondary();
                }
                else
                {
                    if (_local_2 == Trackpad.HOLD)
                    {
                        this.setHold((!(this.held)));
                    }
                    else
                    {
                        if (_local_2 == Trackpad.CLOSE)
                        {
                            dispatchEvent(new Event(Event.CLOSE));
                        }
                        else
                        {
                            if (_local_2 == Trackpad.MIN)
                            {
                                this.applyMin((!(this.mini)), true);
                                dispatchEvent(new Event(MINIMIZE));
                            };
                        };
                    };
                };
            };
        }

        private function onRealClick(_arg_1:MouseEvent):void
        {
            if (((this.busy > 0) || (this.panel == null)))
            {
                return;
            };
            var _local_2:DisplayObject = (_arg_1.target as DisplayObject);
            if (((!(_local_2 == null)) && (this.panel.contains(_local_2))))
            {
                _arg_1.stopImmediatePropagation();
            };
        }

        private function onFocusChange(_arg_1:FocusEvent):void
        {
            var _local_2:DisplayObject = (_arg_1.relatedObject as DisplayObject);
            if ((((this.busy == 0) && (!(_local_2 == null))) && (contains(_local_2))))
            {
                _arg_1.preventDefault();
            };
        }

        private function onAdded(_arg_1:Event):void
        {
            if (((this.st == null) || (!(parent == this.st))))
            {
                return;
            };
            var _local_2:DisplayObject = (_arg_1.target as DisplayObject);
            if ((((_local_2 == null) || (_local_2 == this)) || (!(_local_2.parent == this.st))))
            {
                return;
            };
            var _local_3:int = (this.st.numChildren - 1);
            if (this.st.getChildIndex(this) != _local_3)
            {
                this.st.setChildIndex(this, _local_3);
            };
        }

        private function onCancel(_arg_1:Event):void
        {
            this.endGesture();
        }

        private function endGesture():void
        {
            if (((!(this.part == null)) && (!(this.panel == null))))
            {
                this.panel.press(this.part, false);
            };
            this.part = null;
            this.acc = 0;
        }

        private function padMove(_arg_1:Number, _arg_2:Number, _arg_3:int):void
        {
            var _local_4:Number = Math.sqrt(((_arg_1 * _arg_1) + (_arg_2 * _arg_2)));
            if (_local_4 <= 0)
            {
                return;
            };
            var _local_5:Number = (((_local_4 / this.k) / ((_arg_3 < 4) ? 4 : _arg_3)) * 1000);
            this.vs = ((this.vs > 0) ? ((this.vs * 0.5) + (_local_5 * 0.5)) : _local_5);
            var _local_6:Number = ((this.vs - V0) / (V1 - V0));
            _local_6 = ((_local_6 < 0) ? 0 : ((_local_6 > 1) ? 1 : _local_6));
            var _local_7:Number = (G_MIN + ((((G_MAX - G_MIN) * _local_6) * _local_6) * (3 - (2 * _local_6))));
            this.moveCursor((this.cx + (_arg_1 * _local_7)), (this.cy + (_arg_2 * _local_7)));
        }

        private function moveCursor(_arg_1:Number, _arg_2:Number):void
        {
            this.cx = ((_arg_1 < 0) ? 0 : ((_arg_1 > STAGE_W) ? STAGE_W : _arg_1));
            this.cy = ((_arg_2 < 0) ? 0 : ((_arg_2 > STAGE_H) ? STAGE_H : _arg_2));
            var _local_3:int = Math.round(this.cx);
            var _local_4:int = Math.round(this.cy);
            if (((_local_3 == this.hot.x) && (_local_4 == this.hot.y)))
            {
                return;
            };
            this.hot.x = _local_3;
            this.hot.y = _local_4;
            this.arrow.x = _local_3;
            this.arrow.y = _local_4;
            this.fade();
            if (((((getTimer() - this.pickT) >= PICK_MS) || (this.moveT == null)) || (this.moveT.stage == null)))
            {
                this.refresh();
            };
            this.fire(this.dest(this.moveT), MouseEvent.MOUSE_MOVE);
        }

        private function stripMove(_arg_1:Number):void
        {
            this.acc = (this.acc + _arg_1);
            var _local_2:int;
            while (((this.acc >= WHEEL_PX) && (_local_2 < WHEEL_MAX)))
            {
                this.acc = (this.acc - WHEEL_PX);
                this.wheel(-1);
                _local_2++;
            };
            while (((this.acc <= -(WHEEL_PX)) && (_local_2 < WHEEL_MAX)))
            {
                this.acc = (this.acc + WHEEL_PX);
                this.wheel(1);
                _local_2++;
            };
            if (_local_2 >= WHEEL_MAX)
            {
                this.acc = 0;
            };
        }

        private function wheel(_arg_1:int):void
        {
            if (!this.opened)
            {
                return;
            };
            if (((this.moveT == null) || (this.moveT.stage == null)))
            {
                this.refresh();
            };
            this.fire(this.dest(this.moveT), MouseEvent.MOUSE_WHEEL, true, null, _arg_1);
        }

        private function primary():void
        {
            if (this.held)
            {
                this.setHold(false);
                return;
            };
            var _local_1:InteractiveObject = this.refresh(true);
            if (this.isWalk(_local_1))
            {
                this.walk();
                return;
            };
            this.fire(_local_1, MouseEvent.MOUSE_DOWN);
            this.focusText(_local_1);
            if (!this.opened)
            {
                return;
            };
            this.fire(_local_1, MouseEvent.MOUSE_UP);
            if (((this.opened) && (!(_local_1.stage == null))))
            {
                this.fire(_local_1, MouseEvent.CLICK);
            };
            if (this.opened)
            {
                this.refresh();
            };
        }

        private function secondary():void
        {
            var _local_1:InteractiveObject = this.dest(this.refresh(true));
            this.fire(_local_1, MouseEvent.RIGHT_MOUSE_DOWN);
            this.fire(_local_1, MouseEvent.RIGHT_MOUSE_UP);
            if (_local_1.stage != null)
            {
                this.fire(_local_1, MouseEvent.RIGHT_CLICK);
            };
            if (this.opened)
            {
                this.refresh();
            };
        }

        private function setHold(_arg_1:Boolean, _arg_2:Boolean=true):void
        {
            var _local_4:InteractiveObject;
            var _local_5:Boolean;
            if (_arg_1 == this.held)
            {
                return;
            };
            var _local_3:InteractiveObject = this.refresh(true);
            if (_arg_1)
            {
                this.held = true;
                this.holdT = _local_3;
                this.holdWalk = this.isWalk(_local_3);
                if (!this.holdWalk)
                {
                    if (!this.lpOff)
                    {
                        LongPress.stop();
                        this.lpOff = true;
                    };
                    this.fire(_local_3, MouseEvent.MOUSE_DOWN);
                    this.focusText(_local_3);
                };
            }
            else
            {
                _local_4 = this.holdT;
                _local_5 = this.holdWalk;
                this.held = false;
                this.holdT = null;
                this.holdWalk = false;
                if (_local_5)
                {
                    if (((_arg_2) && (this.isWalk(_local_3))))
                    {
                        this.walk();
                    };
                }
                else
                {
                    this.fire(this.dest(_local_3), MouseEvent.MOUSE_UP);
                    if ((((_arg_2) && (_local_3 == _local_4)) && (!(_local_3.stage == null))))
                    {
                        this.fire(_local_3, MouseEvent.CLICK);
                    };
                };
                if (this.lpOff)
                {
                    this.lpOff = false;
                    if (((!(this.g == null)) && (Mobile.active)))
                    {
                        LongPress.start(this.g);
                    };
                };
            };
            this.sbRestore();
            this.sbHover();
            this.drawArrow();
            if (this.panel != null)
            {
                this.panel.hold = this.held;
            };
        }

        private function walk():void
        {
            var _local_1:*;
            try
            {
                _local_1 = this.g.world;
                if (_local_1 != null)
                {
                    _local_1.walkToPoint(this.hot.x, this.hot.y);
                };
            }
            catch(e:Error)
            {
            };
        }

        private function focusText(_arg_1:InteractiveObject):void
        {
            var _local_2:TextField = (_arg_1 as TextField);
            if ((((_local_2 == null) || (!(_local_2.type == TextFieldType.INPUT))) || (this.st == null)))
            {
                return;
            };
            try
            {
                this.st.focus = _local_2;
                _local_2.setSelection(_local_2.length, _local_2.length);
                var _local_3:* = _local_2;
                (_local_3["requestSoftKeyboard"]());
            }
            catch(e:Error)
            {
            };
        }

        private function isWalk(_arg_1:DisplayObject):Boolean
        {
            var _local_2:DisplayObject = _arg_1;
            while (((!(_local_2 == null)) && (!(_local_2 == this.st))))
            {
                if (_local_2.name == WALK_AREA)
                {
                    return (true);
                };
                _local_2 = _local_2.parent;
            };
            return (false);
        }

        private function dest(_arg_1:InteractiveObject):InteractiveObject
        {
            return (((_arg_1 == null) || (this.isWalk(_arg_1))) ? this.st : _arg_1);
        }

        private function fire(_arg_1:InteractiveObject, _arg_2:String, _arg_3:Boolean=true, _arg_4:InteractiveObject=null, _arg_5:int=0):void
        {
            if (_arg_1 == null)
            {
                return;
            };
            var _local_6:Point = _arg_1.globalToLocal(this.hot);
            var _local_7:Boolean = ((_arg_2 == MouseEvent.MOUSE_DOWN) || ((this.held) && (!(_arg_2 == MouseEvent.MOUSE_UP))));
            this.busy++;
            try
            {
                _arg_1.dispatchEvent(new MouseEvent(_arg_2, _arg_3, false, _local_6.x, _local_6.y, _arg_4, false, false, false, _local_7, _arg_5));
            }
            catch(e:Error)
            {
            };
            this.busy--;
        }

        private function refresh(_arg_1:Boolean=false):InteractiveObject
        {
            this.pickT = getTimer();
            var _local_2:InteractiveObject = this.pick(_arg_1);
            this.moveT = _local_2;
            this.setHover(((_local_2 == this.st) ? null : _local_2));
            return (_local_2);
        }

        private function setHover(_arg_1:InteractiveObject):void
        {
            var _local_7:int;
            if (_arg_1 == this.hoverT)
            {
                return;
            };
            var _local_2:InteractiveObject = this.hoverT;
            var _local_3:Array = this.chain;
            var _local_4:Array = [];
            var _local_5:Dictionary = new Dictionary();
            var _local_6:Dictionary = new Dictionary();
            var _local_8:DisplayObject = _arg_1;
            while (((!(_local_8 == null)) && (!(_local_8 == this.st))))
            {
                _local_4.push(_local_8);
                _local_5[_local_8] = true;
                _local_8 = _local_8.parent;
            };
            _local_7 = 0;
            while (_local_7 < _local_3.length)
            {
                _local_6[_local_3[_local_7]] = true;
                _local_7++;
            };
            this.hoverT = _arg_1;
            this.chain = _local_4;
            this.sbHover();
            if (_local_2 != null)
            {
                this.fire(_local_2, MouseEvent.MOUSE_OUT, true, _arg_1);
                _local_7 = 0;
                while (_local_7 < _local_3.length)
                {
                    if (_local_5[_local_3[_local_7]] != true)
                    {
                        this.fire(InteractiveObject(_local_3[_local_7]), MouseEvent.ROLL_OUT, false, _arg_1);
                    };
                    _local_7++;
                };
                if (this.tipMine)
                {
                    this.closeTip();
                };
            };
            if (_arg_1 != null)
            {
                _local_7 = (_local_4.length - 1);
                while (_local_7 >= 0)
                {
                    if (_local_6[_local_4[_local_7]] != true)
                    {
                        this.fire(InteractiveObject(_local_4[_local_7]), MouseEvent.ROLL_OVER, false, _local_2);
                    };
                    _local_7--;
                };
                this.fire(_arg_1, MouseEvent.MOUSE_OVER, true, _local_2);
                this.overT = getTimer();
                if (((!(this.tipTimer == null)) && (this.tipTimer.running)))
                {
                    this.tipMine = true;
                };
            };
        }

        private function sbHover():void
        {
            var _local_1:SimpleButton = (this.hoverT as SimpleButton);
            if (_local_1 != this.sbBtn)
            {
                this.sbRestore();
            };
            if (((_local_1 == null) || (!(_local_1.enabled))))
            {
                return;
            };
            if (this.sbBtn == null)
            {
                this.sbBtn = _local_1;
                this.sbUp = _local_1.upState;
                this.sbSet = this.sbUp;
            }
            else
            {
                if (_local_1.upState != this.sbSet)
                {
                    this.sbBtn = null;
                    this.sbUp = null;
                    this.sbSet = null;
                    return;
                };
            };
            var _local_2:DisplayObject = (((this.held) && (_local_1 == this.holdT)) ? _local_1.downState : _local_1.overState);
            if (_local_2 == null)
            {
                _local_2 = this.sbUp;
            };
            if (_local_1.upState != _local_2)
            {
                _local_1.upState = _local_2;
            };
            this.sbSet = _local_1.upState;
        }

        private function sbRestore():void
        {
            if ((((!(this.sbBtn == null)) && (this.sbBtn.upState == this.sbSet)) && (!(this.sbSet == this.sbUp))))
            {
                this.sbBtn.upState = this.sbUp;
            };
            this.sbBtn = null;
            this.sbUp = null;
            this.sbSet = null;
        }

        private function pick(_arg_1:Boolean):InteractiveObject
        {
            return (TapPick.at(this.st, this.hot.x, this.hot.y, this, this.skipObj, _arg_1));
        }

        private function hookTip(on:Boolean):void
        {
            if (this.tipTimer != null)
            {
                this.tipTimer.removeEventListener(TimerEvent.TIMER_COMPLETE, this.onTip);
                this.tipTimer = null;
            };
            if (((!(on)) || (this.g == null)))
            {
                return;
            };
            try
            {
                this.tipTimer = (this.g.ui.ToolTip.tOpen as Timer);
            }
            catch(e:Error)
            {
                tipTimer = null;
            };
            if (this.tipTimer != null)
            {
                this.tipTimer.addEventListener(TimerEvent.TIMER_COMPLETE, this.onTip, false, -1, true);
            };
        }

        private function closeTip():void
        {
            var _local_1:MovieClip;
            this.tipMine = false;
            try
            {
                _local_1 = this.g.ui.ToolTip;
                if ((((!(this.tipTimer == null)) && (this.tipTimer.running)) || ((_local_1.cnt.visible) && (!(_local_1.currentLabel == "out")))))
                {
                    _local_1.close();
                };
            }
            catch(e:Error)
            {
            };
        }

        private function onTip(_arg_1:TimerEvent):void
        {
            var _local_2:MovieClip;
            var _local_3:MovieClip;
            var _local_4:DisplayObjectContainer;
            var _local_5:DisplayObject;
            var _local_6:Number;
            var _local_7:Number;
            if ((((!(this.opened)) || (this.mini)) || (this.overT < this.realT)))
            {
                return;
            };
            this.tipMine = true;
            try
            {
                _local_2 = this.g.ui;
                _local_3 = _local_2.ToolTip;
                _local_4 = (_local_3.getChildByName("cnt") as DisplayObjectContainer);
                _local_5 = ((_local_4 != null) ? _local_4.getChildByName("bg") : null);
                if (_local_5 == null)
                {
                    return;
                };
                if (((int(_local_3.x) == int(((STAGE_W - _local_5.width) - 4))) && (int(_local_3.y) == int(((480 - _local_5.height) - 4)))))
                {
                    return;
                };
                _local_6 = ((this.hot.x - (_local_3.width / 2)) - _local_2.x);
                if ((_local_6 + _local_5.width) > STAGE_W)
                {
                    _local_6 = ((STAGE_W - _local_5.width) - 10);
                };
                if (_local_6 < 1)
                {
                    _local_6 = 1;
                };
                _local_7 = ((this.hot.y - _local_3.height) - 15);
                if (_local_7 < 1)
                {
                    _local_7 = ((this.hot.y + this.arrow.height) + 4);
                };
                _local_3.x = int(_local_6);
                _local_3.y = int(_local_7);
            }
            catch(err:Error)
            {
            };
        }


    }
}//package liteAssets.mobile

