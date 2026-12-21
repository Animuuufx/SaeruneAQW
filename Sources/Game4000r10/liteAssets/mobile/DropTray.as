// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.mobile.DropTray

package liteAssets.mobile
{
    import flash.display.Sprite;
    import flash.geom.Rectangle;
    import flash.display.MovieClip;
    import flash.display.Shape;
    import flash.display.Stage;
    import flash.text.TextField;
    import flash.utils.Timer;
    import flash.display.DisplayObject;
    import flash.display.DisplayObjectContainer;
    import flash.geom.Matrix;
    import flash.geom.Point;
    import flash.display.Graphics;
    import flash.events.MouseEvent;
    import flash.events.TimerEvent;
    import flash.events.Event;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import flash.text.*;
    import liteAssets.draw.*;
    import flash.utils.*;
    import flash.filters.*;

    public class DropTray extends Sprite 
    {

        private static const STAGE_W:int = 960;
        private static const STAGE_H:int = 550;
        private static const THRESHOLD_SQ:int = 36;
        private static const EDGE:int = 6;
        private static const GAP:int = 6;
        private static const PAD:int = 5;
        private static const LIFT:int = 4;
        private static const MAX_VIS:int = 6;
        private static const HOLD_MS:int = 500;
        private static const MOVE_SQ:int = 64;
        private static const FADE_MS:int = 150;
        private static const TICK_MS:int = 100;
        private static const PLATE:uint = 0x202020;
        private static const BAR:Rectangle = new Rectangle(347, 487, 267, 40);
        private static const NUM_GLOW:Array = [new GlowFilter(0, 1, 3, 3, 4, 2)];
        private static var inst:DropTray;
        private static var editMode:Boolean = false;

        private var g:MovieClip;
        private var cd:*;
        private var sw:int;
        private var sh:int;
        private var sg:int;
        private var row:Sprite;
        private var plate:Sprite;
        private var outline:Shape;
        private var ghosts:Array = [];
        private var hasPos:Boolean = false;
        private var px:Number = 0;
        private var py:Number = 0;
        private var mst:Stage;
        private var moving:Boolean = false;
        private var followPending:Boolean = false;
        private var msx:Number = 0;
        private var msy:Number = 0;
        private var mox:Number = 0;
        private var moy:Number = 0;
        private var view:Sprite;
        private var strip:Sprite;
        private var fadeL:Sprite;
        private var fadeR:Sprite;
        private var count:Sprite;
        private var countTf:TextField;
        private var slots:Array = [];
        private var byKey:Object = {};
        private var pool:Array = [];
        private var scroller:TouchScroll;
        private var pos:Number = 0;
        private var viewW:int = 0;
        private var contentW:int = -1;
        private var plateW:int = -1;
        private var zones:Array = [];
        private var timer:Timer;
        private var hold:Timer;
        private var busyAt:int = 0;
        private var pst:Stage;
        private var pressSlot:DropSlot;
        private var sx:Number = 0;
        private var sy:Number = 0;
        private var cancelled:Boolean = false;
        private var fired:Boolean = false;
        private var pop:DropPopover;
        private var popSlot:DropSlot;
        private var gst:Stage;
        private var fadeTarget:Number = 1;
        private var fadeFrom:Number = 1;
        private var fadeT0:int = 0;

        public function DropTray(_arg_1:MovieClip)
        {
            this.g = _arg_1;
            tabEnabled = false;
            tabChildren = false;
            this.measureSlots();
            this.sh = DropSlot.slotH(this.sw);
            this.row = new Sprite();
            addChild(this.row);
            this.plate = new Sprite();
            this.row.addChild(this.plate);
            this.outline = new Shape();
            this.outline.visible = false;
            this.row.addChild(this.outline);
            this.view = new Sprite();
            this.view.x = PAD;
            this.row.addChild(this.view);
            this.strip = new Sprite();
            this.view.addChild(this.strip);
            this.fadeL = this.fade(false);
            this.fadeR = this.fade(true);
            this.row.addChild(this.fadeL);
            this.row.addChild(this.fadeR);
            this.count = new Sprite();
            this.count.mouseEnabled = false;
            this.count.mouseChildren = false;
            this.countTf = MailArt.tf(11, 0xFFFFFF, true);
            this.countTf.filters = NUM_GLOW;
            this.count.addChild(this.countTf);
            this.count.visible = false;
            this.row.addChild(this.count);
            this.scroller = TouchScroll.attach(this.row, this.getPos, this.setPos, this.getMax, true);
            this.row.addEventListener(MouseEvent.MOUSE_DOWN, this.onRowDown, false, 0, true);
            this.loadPos();
        }

        public static function sync(cd:*):void
        {
            var t:DropTray;
            var n:int;
            try
            {
                if ((((!(cd == null)) && (Mobile.useDropTray)) && (!(Mobile.game == null))))
                {
                    n = cd.invTree.length;
                };
            }
            catch(e:Error)
            {
                n = 0;
            };
            if (Mobile.useDropTray)
            {
                hideDesktopIcon(Mobile.game);
            };
            if (n <= 0)
            {
                if (inst != null)
                {
                    if (editMode)
                    {
                        inst.emptyOut();
                    }
                    else
                    {
                        inst.destroy();
                    };
                };
                return;
            };
            if (inst == null)
            {
                t = new DropTray(Mobile.game);
                if (!t.attach())
                {
                    t.destroy();
                    return;
                };
                inst = t;
            };
            inst.update(cd);
        }

        public static function close(_arg_1:*):void
        {
            if (((inst == null) || ((!(_arg_1 == null)) && (!(inst.cd == _arg_1)))))
            {
                return;
            };
            if (editMode)
            {
                inst.emptyOut();
            }
            else
            {
                inst.destroy();
            };
        }

        public static function setEditing(_arg_1:Boolean):void
        {
            var _local_2:DropTray;
            if (editMode == _arg_1)
            {
                return;
            };
            editMode = _arg_1;
            if (((((_arg_1) && (inst == null)) && (Mobile.useDropTray)) && (!(Mobile.game == null))))
            {
                _local_2 = new DropTray(Mobile.game);
                if (!_local_2.attach())
                {
                    _local_2.destroy();
                    return;
                };
                inst = _local_2;
            };
            if (inst == null)
            {
                return;
            };
            inst.applyEdit();
            if (((!(_arg_1)) && (inst.slots.length == 0)))
            {
                inst.destroy();
            };
        }

        public static function resetPos():void
        {
            if (inst != null)
            {
                inst.clearPos();
            };
        }

        private static function hideDesktopIcon(_arg_1:MovieClip):void
        {
            var _local_2:DisplayObject;
            try
            {
                _local_2 = (_arg_1.ui.mcPortrait.iconDrops as DisplayObject);
                if (((!(_local_2 == null)) && (_local_2.visible)))
                {
                    _local_2.visible = false;
                };
            }
            catch(e:Error)
            {
            };
        }


        private function measureSlots():void
        {
            var _local_1:DisplayObjectContainer;
            var _local_2:Rectangle;
            var _local_3:Rectangle;
            this.sw = 42;
            this.sg = 3;
            try
            {
                _local_1 = (this.g.ui.mcInterface.actBar as DisplayObjectContainer);
                _local_2 = _local_1.getChildByName("blank0").getBounds((this.g.ui as DisplayObject));
                _local_3 = _local_1.getChildByName("blank1").getBounds((this.g.ui as DisplayObject));
                if (((_local_2.width > 20) && (_local_3.x > _local_2.x)))
                {
                    this.sw = Math.round(_local_2.width);
                    this.sg = Math.max(0, (Math.round((_local_3.x - _local_2.x)) - this.sw));
                };
            }
            catch(e:Error)
            {
            };
        }

        private function attach():Boolean
        {
            var ui:DisplayObjectContainer;
            ui = null;
            try
            {
                ui = (this.g.ui as DisplayObjectContainer);
            }
            catch(e:Error)
            {
                ui = null;
            };
            if (ui == null)
            {
                return (false);
            };
            try
            {
                ui.addChildAt(this, (ui.getChildIndex(this.g.ui.mcInterface) + 1));
            }
            catch(e2:Error)
            {
                ui.addChild(this);
            };
            this.timer = new Timer(TICK_MS);
            this.timer.addEventListener(TimerEvent.TIMER, this.onTick, false, 0, true);
            this.timer.start();
            this.onTick(null);
            return (true);
        }

        public function destroy():void
        {
            var _local_3:DropSlot;
            if (inst == this)
            {
                inst = null;
            };
            if (this.timer != null)
            {
                this.timer.stop();
                this.timer.removeEventListener(TimerEvent.TIMER, this.onTick);
                this.timer = null;
            };
            this.endPress();
            this.endMove();
            this.row.removeEventListener(MouseEvent.MOUSE_DOWN, this.onRowDown);
            if (this.hold != null)
            {
                this.hold.stop();
                this.hold.removeEventListener(TimerEvent.TIMER_COMPLETE, this.onHold);
                this.hold = null;
            };
            this.closePop();
            if (this.pop != null)
            {
                this.pop.destroy();
                this.pop = null;
            };
            if (this.scroller != null)
            {
                this.scroller.detach();
                this.scroller = null;
            };
            removeEventListener(Event.ENTER_FRAME, this.onFade);
            var _local_1:Array = this.slots.concat(this.pool, this.ghosts);
            var _local_2:int;
            while (_local_2 < _local_1.length)
            {
                _local_3 = _local_1[_local_2];
                _local_3.removeEventListener(MouseEvent.MOUSE_DOWN, this.onSlotDown);
                _local_3.dispose();
                _local_2++;
            };
            this.slots = [];
            this.pool = [];
            this.ghosts = [];
            this.byKey = {};
            if (parent != null)
            {
                parent.removeChild(this);
            };
            this.g = null;
            this.cd = null;
        }

        private function update(_arg_1:*):void
        {
            var _local_7:int;
            var _local_11:Object;
            var _local_12:String;
            var _local_13:DropSlot;
            var _local_14:DropSlot;
            this.cd = _arg_1;
            var _local_2:Array = (this.cd.invTree as Array);
            var _local_3:Object = this.cd.itemCount;
            var _local_4:Array = [];
            var _local_5:Object = {};
            var _local_6:Boolean;
            _local_7 = 0;
            while (((!(_local_2 == null)) && (_local_7 < _local_2.length)))
            {
                _local_11 = _local_2[_local_7];
                if (_local_11 != null)
                {
                    _local_12 = String(_local_11.dID);
                    if (_local_5[_local_12] != true)
                    {
                        _local_5[_local_12] = true;
                        _local_13 = (this.byKey[_local_12] as DropSlot);
                        if (_local_13 == null)
                        {
                            _local_13 = ((this.pool.length > 0) ? DropSlot(this.pool.pop()) : this.newSlot());
                            _local_13.key = _local_12;
                            this.strip.addChild(_local_13);
                            _local_6 = true;
                        };
                        _local_13.show(_local_11, int(_local_3[_local_11.dID]), this.g);
                        _local_4.push(_local_13);
                    };
                };
                _local_7++;
            };
            var _local_8:Boolean;
            _local_7 = 0;
            while (_local_7 < this.slots.length)
            {
                _local_14 = this.slots[_local_7];
                if (_local_5[_local_14.key] != true)
                {
                    _local_8 = true;
                    if (_local_14 == this.pressSlot)
                    {
                        this.endPress();
                    };
                    if (_local_14 == this.popSlot)
                    {
                        this.closePop();
                    };
                    if (_local_14.parent != null)
                    {
                        _local_14.parent.removeChild(_local_14);
                    };
                    _local_14.reset();
                    this.pool.push(_local_14);
                };
                _local_7++;
            };
            this.slots = _local_4;
            this.byKey = {};
            _local_7 = 0;
            while (_local_7 < this.slots.length)
            {
                this.byKey[DropSlot(this.slots[_local_7]).key] = this.slots[_local_7];
                _local_7++;
            };
            if (((_local_6) || (_local_8)))
            {
                _local_7 = 0;
                while (_local_7 < this.slots.length)
                {
                    DropSlot(this.slots[_local_7]).owned = DropSlot.isOwned(this.g, DropSlot(this.slots[_local_7]).item);
                    _local_7++;
                };
            };
            var _local_9:Boolean = ((_local_6) && (this.pos >= (this.getMax() - 0.5)));
            var _local_10:Boolean = this.trayBusy();
            if (((_local_9) && (_local_10)))
            {
                this.followPending = true;
            };
            this.layout();
            if (((_local_9) && (!(_local_10))))
            {
                this.setPos(this.getMax());
            };
            if ((((!(this.pop == null)) && (!(this.pop.parent == null))) && (!(this.popSlot == null))))
            {
                this.pop.setQty(int(_local_3[this.popSlot.item.dID]));
                this.placePop();
            };
        }

        private function newSlot():DropSlot
        {
            var _local_1:DropSlot = new DropSlot(this.sw);
            _local_1.addEventListener(MouseEvent.MOUSE_DOWN, this.onSlotDown, false, 0, true);
            return (_local_1);
        }

        private function fade(_arg_1:Boolean):Sprite
        {
            var _local_2:Sprite;
            _local_2 = new Sprite();
            _local_2.mouseEnabled = false;
            _local_2.mouseChildren = false;
            var _local_3:Matrix = new Matrix();
            _local_3.createGradientBox(10, 10, ((_arg_1) ? Math.PI : 0), 0, 0);
            _local_2.graphics.beginGradientFill(GradientType.LINEAR, [PLATE, PLATE, PLATE], [1, 0.7, 0], [0, 110, 0xFF], _local_3);
            _local_2.graphics.drawRect(0, 0, 10, 10);
            _local_2.graphics.endFill();
            _local_2.visible = false;
            return (_local_2);
        }

        private function barRect():Rectangle
        {
            var _local_1:DisplayObjectContainer;
            var _local_2:DisplayObject;
            var _local_3:DisplayObject;
            var _local_4:Rectangle;
            try
            {
                _local_1 = (this.g.ui.mcInterface.actBar as DisplayObjectContainer);
                _local_2 = _local_1.getChildByName("blank0");
                _local_3 = _local_1.getChildByName("blank5");
                if ((((!(_local_2 == null)) && (!(_local_3 == null))) && (!(parent == null))))
                {
                    _local_4 = _local_2.getBounds(parent).union(_local_3.getBounds(parent));
                    if (((_local_4.width > 0) && (_local_4.top > 300)))
                    {
                        return (_local_4);
                    };
                };
            }
            catch(e:Error)
            {
            };
            return (BAR);
        }

        private function layout():void
        {
            var _local_10:Point;
            var _local_11:Rectangle;
            var _local_12:Graphics;
            var _local_13:DropSlot;
            var _local_1:int = this.slots.length;
            var _local_2:int = Math.max(0, (MAX_VIS - _local_1));
            var _local_3:int = (_local_1 + _local_2);
            var _local_4:* = (_local_1 > MAX_VIS);
            this.viewW = ((MAX_VIS * this.sw) + ((MAX_VIS - 1) * this.sg));
            var _local_5:int = ((_local_3 * this.sw) + ((_local_3 - 1) * this.sg));
            var _local_6:int = ((PAD * 2) + this.viewW);
            var _local_7:int = (this.sh + (PAD * 2));
            this.zones = MobileHUD.zones();
            if (!this.moving)
            {
                if (this.hasPos)
                {
                    _local_10 = this.resolve(this.px, this.py, _local_6, _local_7);
                    this.row.x = _local_10.x;
                    this.row.y = _local_10.y;
                }
                else
                {
                    _local_11 = this.barRect();
                    this.row.x = Math.max(EDGE, Math.min(((STAGE_W - EDGE) - _local_6), Math.round(((_local_11.x + (_local_11.width / 2)) - (_local_6 / 2)))));
                    this.row.y = Math.round(((_local_11.top - LIFT) - _local_7));
                };
            };
            if (_local_6 != this.plateW)
            {
                this.plateW = _local_6;
                this.drawPlate(_local_6, _local_7);
            };
            if (_local_5 != this.contentW)
            {
                this.contentW = _local_5;
                _local_12 = this.strip.graphics;
                _local_12.clear();
                _local_12.beginFill(0, 0);
                _local_12.drawRect(0, 0, Math.max(this.viewW, _local_5), this.sh);
                _local_12.endFill();
            };
            var _local_8:int;
            while (_local_8 < _local_1)
            {
                _local_13 = this.slots[_local_8];
                _local_13.x = (_local_8 * (this.sw + this.sg));
                _local_13.y = 0;
                _local_8++;
            };
            this.layoutGhosts(_local_1, _local_2);
            var _local_9:int = Math.round((this.sw * 0.7));
            this.fadeL.x = PAD;
            this.fadeR.x = ((PAD + this.viewW) - _local_9);
            this.fadeL.y = (this.fadeR.y = PAD);
            this.fadeL.width = (this.fadeR.width = _local_9);
            this.fadeL.height = (this.fadeR.height = this.sh);
            this.count.visible = _local_4;
            if (_local_4)
            {
                this.drawCount(_local_1);
            };
            this.pos = Math.max(0, Math.min(this.getMax(), this.pos));
            this.applyScroll();
        }

        private function layoutGhosts(_arg_1:int, _arg_2:int):void
        {
            var _local_3:int;
            var _local_4:DropSlot;
            _local_3 = 0;
            while (_local_3 < _arg_2)
            {
                if (_local_3 < this.ghosts.length)
                {
                    _local_4 = this.ghosts[_local_3];
                }
                else
                {
                    _local_4 = new DropSlot(this.sw);
                    _local_4.mouseEnabled = false;
                    _local_4.alpha = 0.45;
                    _local_4.show(null, 0, this.g);
                    this.ghosts.push(_local_4);
                };
                if (_local_4.parent != this.strip)
                {
                    this.strip.addChild(_local_4);
                };
                _local_4.x = ((_arg_1 + _local_3) * (this.sw + this.sg));
                _local_4.y = 0;
                _local_3++;
            };
            _local_3 = _arg_2;
            while (_local_3 < this.ghosts.length)
            {
                if (this.ghosts[_local_3].parent != null)
                {
                    this.ghosts[_local_3].parent.removeChild(this.ghosts[_local_3]);
                };
                _local_3++;
            };
        }

        private function resolve(_arg_1:Number, _arg_2:Number, _arg_3:Number, _arg_4:Number):Point
        {
            var _local_8:int;
            var _local_9:Rectangle;
            var _local_11:Boolean;
            var _local_12:Number;
            var _local_13:Number;
            var _local_14:Number;
            var _local_15:Number;
            var _local_5:Number = ((STAGE_W - EDGE) - _arg_3);
            var _local_6:Number = ((STAGE_H - EDGE) - _arg_4);
            _arg_1 = Math.max(EDGE, Math.min(_local_5, _arg_1));
            _arg_2 = Math.max(EDGE, Math.min(_local_6, _arg_2));
            var _local_7:Array = [];
            _local_8 = 0;
            while (_local_8 < this.zones.length)
            {
                _local_9 = Rectangle(this.zones[_local_8]).clone();
                _local_9.inflate((GAP * 2), (GAP * 2));
                _local_7.push(_local_9);
                _local_8++;
            };
            _local_9 = this.barRect().clone();
            _local_9.inflate(GAP, GAP);
            _local_7.push(_local_9);
            var _local_10:int;
            while (_local_10 < 6)
            {
                _local_11 = false;
                _local_8 = 0;
                while (_local_8 < _local_7.length)
                {
                    _local_9 = _local_7[_local_8];
                    if (!((((_arg_1 >= _local_9.right) || ((_arg_1 + _arg_3) <= _local_9.left)) || (_arg_2 >= _local_9.bottom)) || ((_arg_2 + _arg_4) <= _local_9.top)))
                    {
                        _local_12 = _arg_1;
                        _local_13 = _arg_2;
                        _local_14 = Number.MAX_VALUE;
                        _local_15 = (_local_9.left - _arg_3);
                        if (((_local_15 >= EDGE) && ((_arg_1 - _local_15) < _local_14)))
                        {
                            _local_14 = (_arg_1 - _local_15);
                            _local_12 = _local_15;
                            _local_13 = _arg_2;
                        };
                        _local_15 = _local_9.right;
                        if (((_local_15 <= _local_5) && ((_local_15 - _arg_1) < _local_14)))
                        {
                            _local_14 = (_local_15 - _arg_1);
                            _local_12 = _local_15;
                            _local_13 = _arg_2;
                        };
                        _local_15 = (_local_9.top - _arg_4);
                        if (((_local_15 >= EDGE) && ((_arg_2 - _local_15) < _local_14)))
                        {
                            _local_14 = (_arg_2 - _local_15);
                            _local_12 = _arg_1;
                            _local_13 = _local_15;
                        };
                        _local_15 = _local_9.bottom;
                        if (((_local_15 <= _local_6) && ((_local_15 - _arg_2) < _local_14)))
                        {
                            _local_14 = (_local_15 - _arg_2);
                            _local_12 = _arg_1;
                            _local_13 = _local_15;
                        };
                        if (_local_14 != Number.MAX_VALUE)
                        {
                            _arg_1 = _local_12;
                            _arg_2 = _local_13;
                            _local_11 = true;
                        };
                    };
                    _local_8++;
                };
                if (!_local_11) break;
                _local_10++;
            };
            return (new Point(Math.round(_arg_1), Math.round(_arg_2)));
        }

        private function loadPos():void
        {
            var p:Object;
            try
            {
                p = this.g.litePreference.data.dOptions.posDrops;
                if ((((!(p == null)) && (!(p.x == null))) && (!(p.y == null))))
                {
                    this.px = Number(p.x);
                    this.py = Number(p.y);
                    this.hasPos = ((!(isNaN(this.px))) && (!(isNaN(this.py))));
                };
            }
            catch(e:Error)
            {
                hasPos = false;
            };
        }

        private function savePos():void
        {
            var _local_1:Object;
            try
            {
                _local_1 = this.g.litePreference.data;
                if (_local_1.dOptions == null)
                {
                    _local_1.dOptions = {};
                };
                _local_1.dOptions.posDrops = {
                    "x":int(this.px),
                    "y":int(this.py)
                };
                this.g.litePreference.flush();
            }
            catch(e:Error)
            {
            };
        }

        private function clearPos():void
        {
            this.hasPos = false;
            this.layout();
            this.placePop();
        }

        private function emptyOut():void
        {
            var _local_2:DropSlot;
            this.endPress();
            this.closePop();
            this.cd = null;
            var _local_1:int;
            while (_local_1 < this.slots.length)
            {
                _local_2 = this.slots[_local_1];
                if (_local_2.parent != null)
                {
                    _local_2.parent.removeChild(_local_2);
                };
                _local_2.reset();
                this.pool.push(_local_2);
                _local_1++;
            };
            this.slots = [];
            this.byKey = {};
            this.layout();
        }

        private function applyEdit():void
        {
            this.endPress();
            this.closePop();
            this.row.mouseChildren = (!(editMode));
            this.outline.visible = editMode;
            if (!editMode)
            {
                this.endMove();
            };
            this.layout();
        }

        private function onRowDown(_arg_1:MouseEvent):void
        {
            if (((!(editMode)) || (stage == null)))
            {
                return;
            };
            this.endMove();
            this.mst = stage;
            this.msx = _arg_1.stageX;
            this.msy = _arg_1.stageY;
            this.mox = this.row.x;
            this.moy = this.row.y;
            this.mst.addEventListener(MouseEvent.MOUSE_MOVE, this.onMoveMove, false, 0, true);
            this.mst.addEventListener(MouseEvent.MOUSE_UP, this.onMoveUp, false, 0, true);
        }

        private function onMoveMove(_arg_1:MouseEvent):void
        {
            var _local_2:Number = (_arg_1.stageX - this.msx);
            var _local_3:Number = (_arg_1.stageY - this.msy);
            if (!this.moving)
            {
                if (((_local_2 * _local_2) + (_local_3 * _local_3)) < THRESHOLD_SQ)
                {
                    return;
                };
                this.moving = true;
            };
            this.row.x = Math.round(Math.max(EDGE, Math.min(((STAGE_W - EDGE) - this.plateW), (this.mox + _local_2))));
            this.row.y = Math.round(Math.max(EDGE, Math.min(((STAGE_H - EDGE) - (this.sh + (PAD * 2))), (this.moy + _local_3))));
            this.placePop();
            _arg_1.updateAfterEvent();
        }

        private function onMoveUp(_arg_1:MouseEvent):void
        {
            var _local_2:Boolean = this.moving;
            this.endMove();
            if (!_local_2)
            {
                return;
            };
            var _local_3:Point = this.resolve(this.row.x, this.row.y, this.plateW, (this.sh + (PAD * 2)));
            this.px = _local_3.x;
            this.py = _local_3.y;
            this.hasPos = true;
            this.savePos();
            this.layout();
            this.placePop();
        }

        private function endMove():void
        {
            if (this.mst != null)
            {
                this.mst.removeEventListener(MouseEvent.MOUSE_MOVE, this.onMoveMove);
                this.mst.removeEventListener(MouseEvent.MOUSE_UP, this.onMoveUp);
                this.mst = null;
            };
            this.moving = false;
        }

        private function drawPlate(_arg_1:int, _arg_2:int):void
        {
            var _local_3:Graphics = this.outline.graphics;
            _local_3.clear();
            _local_3.lineStyle(2, 15255671, 1);
            _local_3.drawRoundRect(0, 0, _arg_1, _arg_2, (PAD * 3), (PAD * 3));
            var _local_4:Graphics = this.plate.graphics;
            _local_4.clear();
            var _local_5:Number = (PAD * 3);
            var _local_6:Matrix = new Matrix();
            _local_6.createGradientBox(_arg_1, _arg_2, (Math.PI / 2), 0, 0);
            _local_4.lineStyle(1, 0, 1, true);
            _local_4.beginGradientFill(GradientType.LINEAR, [0x181818, 0x292929], [0.92, 0.92], [0, 0xFF], _local_6);
            _local_4.drawRoundRect(0, 0, _arg_1, _arg_2, _local_5, _local_5);
            _local_4.endFill();
            _local_4.lineStyle(1, 0x535353, 1, true);
            _local_4.moveTo((_local_5 / 2), 1.5);
            _local_4.lineTo((_arg_1 - (_local_5 / 2)), 1.5);
        }

        private function drawCount(_arg_1:int):void
        {
            this.countTf.text = String(_arg_1);
            var _local_2:int = 14;
            var _local_3:int = Math.max(16, (Math.ceil(this.countTf.textWidth) + 8));
            var _local_4:Graphics = this.count.graphics;
            _local_4.clear();
            _local_4.lineStyle(1, MailArt.TRIM, 1, true);
            _local_4.beginFill(0x111111, 0.9);
            _local_4.drawRoundRect(0, 0, _local_3, _local_2, _local_2, _local_2);
            _local_4.endFill();
            this.countTf.x = Math.round(((_local_3 - this.countTf.width) / 2));
            this.countTf.y = Math.round(((_local_2 - this.countTf.height) / 2));
            this.count.x = ((this.plateW - _local_3) - 2);
            this.count.y = -6;
        }

        private function getPos():Number
        {
            return (this.pos);
        }

        private function trayBusy():Boolean
        {
            return ((((!(this.pressSlot == null)) || (!(this.popSlot == null))) || (this.moving)) || (TouchScroll.dragging));
        }

        private function setPos(_arg_1:Number):void
        {
            this.followPending = false;
            this.pos = Math.max(0, Math.min(this.getMax(), _arg_1));
            this.applyScroll();
            this.placePop();
        }

        private function getMax():Number
        {
            return (Math.max(0, (this.contentW - this.viewW)));
        }

        private function applyScroll():void
        {
            this.view.scrollRect = new Rectangle(Math.round(this.pos), -(PAD), this.viewW, (this.sh + (PAD * 2)));
            var _local_1:Number = this.getMax();
            this.fadeL.visible = (this.pos > 0.5);
            this.fadeR.visible = (this.pos < (_local_1 - 0.5));
        }

        private function onTick(_arg_1:TimerEvent):void
        {
            if (((this.g == null) || (stage == null)))
            {
                return;
            };
            if (((!(this.busyAt == 0)) && ((getTimer() - this.busyAt) > 3000)))
            {
                this.busyAt = 0;
                if (this.pop != null)
                {
                    this.pop.busy = false;
                };
            };
            var _local_2:Boolean = ((MobileHUD.windowOpenCached(this.g)) || (this.chatFocused()));
            this.fadeTo((!(_local_2)));
            if (_local_2)
            {
                this.endPress();
                this.closePop();
                return;
            };
            hideDesktopIcon(this.g);
            if (((this.followPending) && (!(this.trayBusy()))))
            {
                this.setPos(this.getMax());
            };
            if (!this.sameZones(MobileHUD.zones()))
            {
                this.layout();
                this.placePop();
            };
        }

        private function chatFocused():Boolean
        {
            try
            {
                return ((!(this.g.stage == null)) && (this.g.stage.focus is TextField));
            }
            catch(e:Error)
            {
            };
            return (false);
        }

        private function sameZones(_arg_1:Array):Boolean
        {
            if (_arg_1 == this.zones)
            {
                return (true);
            };
            if (_arg_1.length != this.zones.length)
            {
                return (false);
            };
            var _local_2:int;
            while (_local_2 < _arg_1.length)
            {
                if (!Rectangle(_arg_1[_local_2]).equals(this.zones[_local_2]))
                {
                    return (false);
                };
                _local_2++;
            };
            return (true);
        }

        private function fadeTo(_arg_1:Boolean):void
        {
            var _local_2:Number = ((_arg_1) ? 1 : 0);
            if (_local_2 == this.fadeTarget)
            {
                return;
            };
            this.fadeTarget = _local_2;
            this.fadeFrom = alpha;
            this.fadeT0 = getTimer();
            mouseChildren = _arg_1;
            visible = true;
            addEventListener(Event.ENTER_FRAME, this.onFade, false, 0, true);
        }

        private function onFade(_arg_1:Event):void
        {
            var _local_2:Number = Math.min(1, ((getTimer() - this.fadeT0) / FADE_MS));
            alpha = (this.fadeFrom + ((this.fadeTarget - this.fadeFrom) * _local_2));
            if (_local_2 < 1)
            {
                return;
            };
            removeEventListener(Event.ENTER_FRAME, this.onFade);
            visible = (this.fadeTarget > 0);
        }

        private function onSlotDown(_arg_1:MouseEvent):void
        {
            if (((this.fadeTarget < 1) || (stage == null)))
            {
                return;
            };
            this.endPress();
            this.pressSlot = DropSlot(_arg_1.currentTarget);
            this.sx = _arg_1.stageX;
            this.sy = _arg_1.stageY;
            this.cancelled = false;
            this.fired = false;
            this.pressSlot.pressed = true;
            this.pst = stage;
            this.pst.addEventListener(MouseEvent.MOUSE_MOVE, this.onPressMove, false, 0, true);
            this.pst.addEventListener(MouseEvent.MOUSE_UP, this.onPressUp, false, 0, true);
            if (this.hold == null)
            {
                this.hold = new Timer(HOLD_MS, 1);
                this.hold.addEventListener(TimerEvent.TIMER_COMPLETE, this.onHold, false, 0, true);
            };
            this.hold.reset();
            this.hold.start();
        }

        private function onPressMove(_arg_1:MouseEvent):void
        {
            if (((this.pressSlot == null) || (this.cancelled)))
            {
                return;
            };
            var _local_2:Number = (_arg_1.stageX - this.sx);
            var _local_3:Number = (_arg_1.stageY - this.sy);
            if (((((_local_2 * _local_2) + (_local_3 * _local_3)) < MOVE_SQ) && (!(TouchScroll.dragging))))
            {
                return;
            };
            this.cancelled = true;
            this.pressSlot.pressed = false;
            if (this.hold != null)
            {
                this.hold.stop();
            };
        }

        private function onHold(_arg_1:TimerEvent):void
        {
            var _local_2:DropSlot = this.pressSlot;
            if (((((_local_2 == null) || (this.cancelled)) || (this.fired)) || (TouchScroll.dragging)))
            {
                return;
            };
            this.fired = true;
            _local_2.pressed = false;
            this.closePop();
            this.act(DropPopover.PREVIEW, _local_2.item);
        }

        private function onPressUp(_arg_1:MouseEvent):void
        {
            var _local_2:DropSlot = this.pressSlot;
            var _local_3:Boolean = (((((!(_local_2 == null)) && (!(this.cancelled))) && (!(this.fired))) && (!(_local_2.stage == null))) && (_local_2.hitTestPoint(_arg_1.stageX, _arg_1.stageY)));
            this.endPress();
            if (!_local_3)
            {
                return;
            };
            if ((((this.popSlot == _local_2) && (!(this.pop == null))) && (!(this.pop.parent == null))))
            {
                this.closePop();
            }
            else
            {
                this.openPop(_local_2);
            };
        }

        private function endPress():void
        {
            if (this.pst != null)
            {
                this.pst.removeEventListener(MouseEvent.MOUSE_MOVE, this.onPressMove);
                this.pst.removeEventListener(MouseEvent.MOUSE_UP, this.onPressUp);
                this.pst = null;
            };
            if (this.hold != null)
            {
                this.hold.stop();
            };
            if (this.pressSlot != null)
            {
                this.pressSlot.pressed = false;
            };
            this.pressSlot = null;
        }

        private function openPop(_arg_1:DropSlot):void
        {
            if ((((_arg_1 == null) || (_arg_1.item == null)) || (this.cd == null)))
            {
                return;
            };
            if (this.pop == null)
            {
                this.pop = new DropPopover(this.g, this.onPopAction);
            };
            if (this.popSlot != null)
            {
                this.popSlot.selected = false;
            };
            this.popSlot = _arg_1;
            _arg_1.selected = true;
            var _local_2:Number = (_arg_1.x - this.pos);
            if (_local_2 < 0)
            {
                this.setPos(_arg_1.x);
            }
            else
            {
                if ((_local_2 + this.sw) > this.viewW)
                {
                    this.setPos(((_arg_1.x + this.sw) - this.viewW));
                };
            };
            addChild(this.pop);
            var _local_3:Boolean = DropSlot.isOwned(this.g, _arg_1.item);
            _arg_1.owned = _local_3;
            this.busyAt = 0;
            this.pop.open(_arg_1.item, int(this.cd.itemCount[_arg_1.item.dID]), _arg_1.key, _local_3);
            this.placePop();
            if ((((this.gst == null) && (!(this.g == null))) && (!(this.g.stage == null))))
            {
                this.gst = this.g.stage;
                this.gst.addEventListener(MouseEvent.MOUSE_DOWN, this.onStageDown, true, 0, true);
            };
        }

        private function placePop():void
        {
            if ((((this.pop == null) || (this.pop.parent == null)) || (this.popSlot == null)))
            {
                return;
            };
            var _local_1:Number = Math.max(0, Math.min(this.viewW, ((this.popSlot.x - this.pos) + (this.sw / 2))));
            var _local_2:Number = (this.row.y - GAP);
            if ((_local_2 - this.pop.boxH) < EDGE)
            {
                _local_2 = ((((this.row.y + this.sh) + (PAD * 2)) + GAP) + this.pop.boxH);
            };
            this.pop.place(((this.row.x + PAD) + _local_1), _local_2, this.zones);
        }

        private function closePop():void
        {
            this.busyAt = 0;
            if (this.popSlot != null)
            {
                this.popSlot.selected = false;
            };
            this.popSlot = null;
            if (((!(this.pop == null)) && (!(this.pop.parent == null))))
            {
                this.pop.parent.removeChild(this.pop);
            };
            if (this.gst != null)
            {
                this.gst.removeEventListener(MouseEvent.MOUSE_DOWN, this.onStageDown, true);
                this.gst = null;
            };
        }

        private function onStageDown(_arg_1:MouseEvent):void
        {
            var _local_2:DisplayObject = (_arg_1.target as DisplayObject);
            if (((!(_local_2 == null)) && (((!(this.pop == null)) && (this.pop.contains(_local_2))) || (this.row.contains(_local_2)))))
            {
                return;
            };
            this.closePop();
        }

        private function onPopAction(_arg_1:String):void
        {
            if (this.pop == null)
            {
                return;
            };
            var _local_2:Object = this.pop.item;
            if (_local_2 == null)
            {
                this.closePop();
                return;
            };
            if (_arg_1 == DropPopover.ACCEPT)
            {
                if (this.send(_local_2))
                {
                    this.pop.busy = true;
                    this.busyAt = (getTimer() | 0x01);
                };
                return;
            };
            this.closePop();
            this.act(_arg_1, _local_2);
        }

        private function act(_arg_1:String, _arg_2:Object):void
        {
            if (((this.cd == null) || (_arg_2 == null)))
            {
                return;
            };
            try
            {
                if (_arg_1 == DropPopover.DECLINE)
                {
                    this.cd.declineDrop(_arg_2);
                }
                else
                {
                    if (_arg_1 == DropPopover.PREVIEW)
                    {
                        this.cd.previewDrop(_arg_2);
                    }
                    else
                    {
                        if (_arg_1 == DropPopover.BLOCK)
                        {
                            this.cd.blacklist(_arg_2);
                        };
                    };
                };
            }
            catch(e:Error)
            {
            };
        }

        private function send(_arg_1:Object):Boolean
        {
            if (((this.cd == null) || (_arg_1 == null)))
            {
                return (false);
            };
            try
            {
                return (this.cd.requestDrop(_arg_1, true) == true);
            }
            catch(e:Error)
            {
            };
            return (false);
        }


    }
}//package liteAssets.mobile

