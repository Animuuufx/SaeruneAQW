// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.mobile.ActionPad

package liteAssets.mobile
{
    import flash.display.Sprite;
    import flash.filters.GlowFilter;
    import flash.display.MovieClip;
    import flash.display.Shape;
    import flash.display.Stage;
    import flash.utils.Timer;
    import flash.events.TimerEvent;
    import flash.display.DisplayObjectContainer;
    import flash.display.DisplayObject;
    import flash.events.Event;
    import flash.text.TextField;
    import flash.events.MouseEvent;
    import flash.display.Graphics;
    import flash.geom.Rectangle;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import flash.text.*;
    import liteAssets.draw.*;
    import flash.utils.*;
    import flash.filters.*;

    public class ActionPad extends Sprite 
    {

        private static const STAGE_W:int = 960;
        private static const LIMIT_Y:int = 500;
        private static const EDGE:int = 6;
        private static const THRESHOLD_SQ:int = 36;
        private static const SLIDE_MS:int = 150;
        private static const TRAY_X:int = 360;
        private static const TRAY_Y:int = 60;
        private static const BTN_TOP:int = 110;
        private static const BTN_BOTTOM:int = 330;
        private static const DESK_H:int = 30;
        private static const DONE_W:int = 76;
        private static const DONE_H:int = 28;
        private static const EDIT_INK:uint = 0xFFCC00;
        private static const GLYPH_OUTLINE:GlowFilter = new GlowFilter(0, 1, 3, 3, 8, 2);
        private static var inst:ActionPad;
        private static var seq:int = 0;

        private var g:MovieClip;
        private var touch:Boolean;
        private var bh:int;
        private var hw:int;
        private var gap:int;
        private var fs:int;
        private var trayBox:Sprite = new Sprite();
        private var handle:VolumeButton;
        private var glyph:Shape = new Shape();
        private var strip:Sprite = new Sprite();
        private var loose:Sprite = new Sprite();
        private var trayBtns:Array = [];
        private var looseBtns:Array = [];
        private var hudEdit:Boolean = false;
        private var selfEdit:Boolean = false;
        private var editMode:Boolean = false;
        private var done:VolumeButton;
        private var dirLeft:Boolean = false;
        private var p:Number = 0;
        private var pFrom:Number = 0;
        private var pTo:Number = 0;
        private var t0:int = 0;
        private var dragObj:Sprite;
        private var dst:Stage;
        private var dsx:Number = 0;
        private var dsy:Number = 0;
        private var dox:Number = 0;
        private var doy:Number = 0;
        private var moving:Boolean = false;
        private var rectList:Array = [];
        private var _ver:int = 0;
        private var timer:Timer;

        public function ActionPad(_arg_1:MovieClip)
        {
            this.g = _arg_1;
            this.touch = Mobile.active;
            this.bh = ((this.touch) ? Math.round((Mobile.touchPx() * Mobile.uiScale)) : DESK_H);
            this.hw = Math.round((this.bh * 0.8));
            this.gap = Math.max(4, Math.round((this.bh / 11)));
            this.fs = Math.max(12, Math.min(16, Math.round((this.bh * 0.24))));
            this.handle = new VolumeButton(this.hw, this.bh, null);
            this.glyph.filters = [GLYPH_OUTLINE];
            this.handle.addChild(this.glyph);
            this.handle.addEventListener(MouseEvent.CLICK, this.onHandle, false, 0, true);
            this.trayBox.addChild(this.strip);
            this.trayBox.addChild(this.handle);
            this.trayBox.addEventListener(MouseEvent.MOUSE_DOWN, this.onDown, false, 0, true);
            addChild(this.trayBox);
            addChild(this.loose);
            visible = false;
            LongPress.skip(this);
            this.p = ((QuickActions.expanded) ? 1 : 0);
            QuickActions.events.addEventListener(Event.CHANGE, this.onChange, false, 0, true);
            this.rebuild();
            this.timer = new Timer(150);
            this.timer.addEventListener(TimerEvent.TIMER, this.onTick, false, 0, true);
            this.timer.start();
            this.onTick(null);
        }

        public static function start(game:MovieClip):void
        {
            if ((((!(inst == null)) && (inst.g == game)) && (inst.touch == Mobile.active)))
            {
                return;
            };
            stop();
            try
            {
                inst = new ActionPad(game);
            }
            catch(e:Error)
            {
                inst = null;
            };
        }

        public static function stop():void
        {
            if (inst == null)
            {
                return;
            };
            inst.destroy();
            inst = null;
        }

        public static function get current():ActionPad
        {
            return (inst);
        }

        public static function setEditing(_arg_1:Boolean):void
        {
            if (inst == null)
            {
                return;
            };
            inst.hudEdit = _arg_1;
            inst.applyEdit();
        }

        public static function resetPositions():void
        {
            if (inst != null)
            {
                inst.rebuild();
            };
        }

        public static function beginMove():Boolean
        {
            if (((inst == null) || (!(inst.hasActions))))
            {
                return (false);
            };
            inst.selfEdit = true;
            inst.applyEdit();
            return (true);
        }


        public function get ver():int
        {
            return (this._ver);
        }

        public function get rects():Array
        {
            return (this.rectList);
        }

        private function get hasActions():Boolean
        {
            return ((this.trayBtns.length + this.looseBtns.length) > 0);
        }

        private function destroy():void
        {
            this.endDrag();
            if (this.timer != null)
            {
                this.timer.stop();
                this.timer.removeEventListener(TimerEvent.TIMER, this.onTick);
                this.timer = null;
            };
            removeEventListener(Event.ENTER_FRAME, this.onSlide);
            QuickActions.events.removeEventListener(Event.CHANGE, this.onChange);
            this.clearBtns(this.trayBtns);
            this.clearBtns(this.looseBtns);
            this.handle.removeEventListener(MouseEvent.CLICK, this.onHandle);
            this.trayBox.removeEventListener(MouseEvent.MOUSE_DOWN, this.onDown);
            if (this.done != null)
            {
                this.done.removeEventListener(MouseEvent.CLICK, this.onDone);
            };
            if (parent != null)
            {
                parent.removeChild(this);
            };
            this.g = null;
        }

        private function onTick(e:TimerEvent):void
        {
            if (this.g == null)
            {
                return;
            };
            if (!this.hasActions)
            {
                if (visible)
                {
                    visible = false;
                };
                if (parent != null)
                {
                    parent.removeChild(this);
                };
                return;
            };
            this.attach();
            var show:Boolean = this.editMode;
            if (!show)
            {
                try
                {
                    show = ((((((!(this.g.world == null)) && (!(this.g.world.myAvatar == null))) && (!(this.g.world.bitWalk == false))) && (!(MobileHUD.windowOpenCached(this.g)))) && (!(MobileHUD.frontGame(this.g)))) && (!((this.touch) && (this.g.stage.focus is TextField))));
                }
                catch(err:Error)
                {
                    show = false;
                };
            };
            if (!show)
            {
                this.endDrag();
            };
            visible = show;
        }

        private function attach():void
        {
            var ui:DisplayObjectContainer;
            var hi:int;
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
                return;
            };
            if (parent != ui)
            {
                try
                {
                    ui.addChildAt(this, ui.getChildIndex(this.g.ui.mcInterface));
                }
                catch(e2:Error)
                {
                    ui.addChild(this);
                };
            };
            var hud:DisplayObject = MobileHUD.instance;
            if (((!(hud == null)) && (hud.parent == ui)))
            {
                hi = ui.getChildIndex(hud);
                if (hi > ui.getChildIndex(this))
                {
                    ui.setChildIndex(this, hi);
                };
            };
        }

        private function onChange(_arg_1:Event):void
        {
            this.rebuild();
            this.onTick(null);
        }

        private function rebuild():void
        {
            var _local_1:String;
            var _local_2:VolumeButton;
            this.endDrag();
            this.clearBtns(this.trayBtns);
            this.clearBtns(this.looseBtns);
            for each (_local_1 in QuickActions.tray)
            {
                this.trayBtns.push(this.makeBtn(_local_1, this.strip));
            };
            for each (_local_1 in QuickActions.buttons)
            {
                _local_2 = this.makeBtn(_local_1, this.loose);
                _local_2.addEventListener(MouseEvent.MOUSE_DOWN, this.onDown, false, 0, true);
                this.looseBtns.push(_local_2);
            };
            if (((!(this.hasActions)) && (this.selfEdit)))
            {
                this.selfEdit = false;
                this.applyEdit();
            };
            this.layout();
        }

        private function clearBtns(_arg_1:Array):void
        {
            var _local_2:VolumeButton;
            for each (_local_2 in _arg_1)
            {
                _local_2.removeEventListener(MouseEvent.CLICK, this.onAct);
                _local_2.removeEventListener(MouseEvent.MOUSE_DOWN, this.onDown);
                if (_local_2.parent != null)
                {
                    _local_2.parent.removeChild(_local_2);
                };
            };
            _arg_1.length = 0;
        }

        private function makeBtn(_arg_1:String, _arg_2:Sprite):VolumeButton
        {
            var _local_3:String = QuickActions.label(_arg_1);
            var _local_4:TextField = MailArt.tf(this.fs, 0xFFFFFF, true);
            _local_4.text = _local_3;
            var _local_5:VolumeButton = new VolumeButton(Math.max(Math.round((this.bh * 1.4)), (Math.ceil(_local_4.textWidth) + 22)), this.bh, _local_3, this.fs);
            _local_5.name = _arg_1;
            _local_5.addEventListener(MouseEvent.CLICK, this.onAct, false, 0, true);
            _arg_2.addChild(_local_5);
            return (_local_5);
        }

        private function opts():Object
        {
            var _local_1:Object;
            try
            {
                _local_1 = this.g.litePreference.data;
                if (_local_1.dOptions == null)
                {
                    _local_1.dOptions = {};
                };
                return (_local_1.dOptions);
            }
            catch(e:Error)
            {
            };
            return ({});
        }

        private function flush():void
        {
            try
            {
                this.g.litePreference.flush();
            }
            catch(e:Error)
            {
            };
        }

        private function applyEdit():void
        {
            var _local_1:Boolean = ((this.hudEdit) || (this.selfEdit));
            if (((this.selfEdit) && (this.done == null)))
            {
                this.done = new VolumeButton(DONE_W, DONE_H, "Done");
                if (this.touch)
                {
                    this.done.scaleX = (this.done.scaleY = (Mobile.touchPx(7) / DONE_H));
                };
                this.done.x = Math.round(((STAGE_W - (DONE_W * this.done.scaleX)) / 2));
                this.done.y = 10;
                this.done.addEventListener(MouseEvent.CLICK, this.onDone, false, 0, true);
                addChild(this.done);
            };
            if (this.done != null)
            {
                this.done.visible = this.selfEdit;
            };
            if (this.editMode == _local_1)
            {
                return;
            };
            this.editMode = _local_1;
            this.endDrag();
            this.layout();
            this.onTick(null);
        }

        private function onDone(_arg_1:MouseEvent):void
        {
            this.selfEdit = false;
            this.applyEdit();
        }

        private function layout():void
        {
            var _local_8:VolumeButton;
            var _local_9:Object;
            var _local_1:Object = this.opts();
            var _local_2:Object = _local_1.posQaTray;
            var _local_3:Boolean = QuickActions.left;
            this.trayBox.visible = (this.trayBtns.length > 0);
            this.trayBox.x = (((!(_local_2 == null)) && (!(_local_2.x == null))) ? Number(_local_2.x) : ((_local_3) ? ((STAGE_W - TRAY_X) - this.hw) : TRAY_X));
            this.trayBox.y = (((!(_local_2 == null)) && (!(_local_2.y == null))) ? Number(_local_2.y) : TRAY_Y);
            this.clampTo(this.trayBox, this.hw, this.bh);
            this.layoutStrip();
            var _local_4:Object = _local_1.posQaBtns;
            var _local_5:Number = (STAGE_W - EDGE);
            var _local_6:Number = BTN_TOP;
            var _local_7:Number = 0;
            for each (_local_8 in this.looseBtns)
            {
                _local_9 = ((_local_4 != null) ? _local_4[_local_8.name] : null);
                if ((((!(_local_9 == null)) && (!(_local_9.x == null))) && (!(_local_9.y == null))))
                {
                    _local_8.x = Number(_local_9.x);
                    _local_8.y = Number(_local_9.y);
                }
                else
                {
                    if ((_local_6 + this.bh) > BTN_BOTTOM)
                    {
                        _local_5 = (_local_5 - (_local_7 + this.gap));
                        _local_6 = BTN_TOP;
                        _local_7 = 0;
                    };
                    _local_8.x = (_local_5 - _local_8.width);
                    _local_8.y = _local_6;
                    _local_6 = (_local_6 + (this.bh + this.gap));
                    _local_7 = Math.max(_local_7, _local_8.width);
                };
                this.clampTo(_local_8, _local_8.width, this.bh);
            };
            this.drawGlyph();
            this.placeStrip();
        }

        private function layoutStrip():void
        {
            var _local_2:VolumeButton;
            var _local_3:Number;
            var _local_4:Number;
            var _local_5:Boolean;
            var _local_10:Number;
            var _local_1:Number = 0;
            for each (_local_2 in this.trayBtns)
            {
                _local_1 = Math.max(_local_1, _local_2.width);
            };
            _local_3 = ((this.trayBox.x - this.gap) - EDGE);
            _local_4 = ((STAGE_W - EDGE) - ((this.trayBox.x + this.hw) + this.gap));
            _local_5 = QuickActions.left;
            if (((_local_5) ? _local_3 : _local_4) < _local_1)
            {
                _local_5 = (!(_local_5));
            };
            this.dirLeft = _local_5;
            var _local_6:Number = ((_local_5) ? _local_3 : _local_4);
            var _local_7:* = ((this.trayBox.y - EDGE) > ((LIMIT_Y - EDGE) - (this.trayBox.y + this.bh)));
            var _local_8:Number = 0;
            var _local_9:int;
            for each (_local_2 in this.trayBtns)
            {
                _local_10 = _local_2.width;
                if (((_local_8 > 0) && ((_local_8 + _local_10) > _local_6)))
                {
                    _local_8 = 0;
                    _local_9++;
                };
                _local_2.x = ((_local_5) ? ((-(this.gap) - _local_8) - _local_10) : ((this.hw + this.gap) + _local_8));
                _local_2.y = (((_local_7) ? -(_local_9) : _local_9) * (this.bh + this.gap));
                _local_8 = (_local_8 + (_local_10 + this.gap));
            };
        }

        private function clampTo(_arg_1:DisplayObject, _arg_2:Number, _arg_3:Number):void
        {
            _arg_1.x = Math.round(Math.max(EDGE, Math.min(((STAGE_W - EDGE) - _arg_2), _arg_1.x)));
            _arg_1.y = Math.round(Math.max(EDGE, Math.min(((LIMIT_Y - EDGE) - _arg_3), _arg_1.y)));
        }

        private function drawGlyph():void
        {
            var _local_1:Graphics = this.glyph.graphics;
            _local_1.clear();
            var _local_2:int = ((this.dirLeft) ? -1 : 1);
            var _local_3:Boolean = ((QuickActions.expanded) || (this.editMode));
            var _local_4:Number = ((this.bh * 0.5) / 16);
            var _local_5:Number = (((this.hw / 2) - ((_local_2 * 3) * _local_4)) - (5 * _local_4));
            var _local_6:Number = ((this.bh / 2) - (8 * _local_4));
            _local_1.lineStyle();
            _local_1.beginFill(0xFFFFFF);
            _local_1.moveTo((_local_5 + (6 * _local_4)), _local_6);
            _local_1.lineTo((_local_5 + (1 * _local_4)), (_local_6 + (9 * _local_4)));
            _local_1.lineTo((_local_5 + (4.5 * _local_4)), (_local_6 + (9 * _local_4)));
            _local_1.lineTo((_local_5 + (3 * _local_4)), (_local_6 + (16 * _local_4)));
            _local_1.lineTo((_local_5 + (9 * _local_4)), (_local_6 + (6 * _local_4)));
            _local_1.lineTo((_local_5 + (5.5 * _local_4)), (_local_6 + (6 * _local_4)));
            _local_1.lineTo((_local_5 + (7 * _local_4)), _local_6);
            _local_1.lineTo((_local_5 + (6 * _local_4)), _local_6);
            _local_1.endFill();
            var _local_7:Number = ((_local_2 > 0) ? (this.hw - (6 * _local_4)) : (6 * _local_4));
            var _local_8:Number = (this.bh / 2);
            var _local_9:Number = ((((_local_3) ? -(_local_2) : _local_2) * 2.5) * _local_4);
            _local_1.lineStyle((2.5 * _local_4), 0xFFFFFF, 1, true, LineScaleMode.NORMAL, CapsStyle.ROUND, JointStyle.ROUND);
            _local_1.moveTo((_local_7 - _local_9), (_local_8 - (5 * _local_4)));
            _local_1.lineTo((_local_7 + _local_9), _local_8);
            _local_1.lineTo((_local_7 - _local_9), (_local_8 + (5 * _local_4)));
        }

        private function onHandle(_arg_1:MouseEvent):void
        {
            if (this.editMode)
            {
                return;
            };
            QuickActions.expanded = (!(QuickActions.expanded));
            this.drawGlyph();
            this.pFrom = this.p;
            this.pTo = ((QuickActions.expanded) ? 1 : 0);
            this.t0 = getTimer();
            addEventListener(Event.ENTER_FRAME, this.onSlide, false, 0, true);
        }

        private function onSlide(_arg_1:Event):void
        {
            var _local_2:Number = Math.min(1, ((getTimer() - this.t0) / SLIDE_MS));
            this.p = (this.pFrom + ((this.pTo - this.pFrom) * _local_2));
            this.placeStrip();
            if (_local_2 >= 1)
            {
                removeEventListener(Event.ENTER_FRAME, this.onSlide);
            };
        }

        private function placeStrip():void
        {
            var _local_1:Number = ((this.editMode) ? 1 : this.p);
            var _local_2:int = ((this.dirLeft) ? -1 : 1);
            this.strip.x = ((-(_local_2) * (1 - _local_1)) * 16);
            this.strip.alpha = _local_1;
            this.strip.visible = (_local_1 > 0);
            this.strip.mouseChildren = (_local_1 >= 1);
            this.updateRects();
        }

        private function updateRects():void
        {
            var _local_2:VolumeButton;
            var _local_3:Boolean;
            var _local_4:int;
            var _local_5:Rectangle;
            var _local_6:Rectangle;
            var _local_7:Rectangle;
            var _local_1:Array = [];
            if (this.trayBox.visible)
            {
                _local_5 = new Rectangle(this.trayBox.x, this.trayBox.y, this.hw, this.bh);
                if (((this.strip.visible) && (this.strip.numChildren > 0)))
                {
                    _local_6 = this.strip.getBounds(this);
                    _local_6.offset(-(this.strip.x), 0);
                    _local_5 = _local_5.union(_local_6);
                };
                _local_1.push(_local_5);
            };
            for each (_local_2 in this.looseBtns)
            {
                _local_1.push(new Rectangle(_local_2.x, _local_2.y, _local_2.width, this.bh));
            };
            _local_3 = (_local_1.length == this.rectList.length);
            _local_4 = 0;
            while (((_local_3) && (_local_4 < _local_1.length)))
            {
                _local_3 = Rectangle(_local_1[_local_4]).equals(this.rectList[_local_4]);
                _local_4++;
            };
            graphics.clear();
            if (this.editMode)
            {
                graphics.lineStyle(2, EDIT_INK, 0.9, true);
                for each (_local_7 in _local_1)
                {
                    graphics.drawRoundRect((_local_7.x - 3), (_local_7.y - 3), (_local_7.width + 6), (_local_7.height + 6), 10, 10);
                };
            };
            if (_local_3)
            {
                return;
            };
            this.rectList = _local_1;
            this._ver = ++seq;
        }

        private function onAct(_arg_1:MouseEvent):void
        {
            if (((this.editMode) || (this.moving)))
            {
                return;
            };
            QuickActions.run(DisplayObject(_arg_1.currentTarget).name);
        }

        private function onDown(_arg_1:MouseEvent):void
        {
            if (((!(this.editMode)) || (stage == null)))
            {
                return;
            };
            this.endDrag();
            this.dragObj = Sprite(_arg_1.currentTarget);
            this.dst = stage;
            this.dsx = _arg_1.stageX;
            this.dsy = _arg_1.stageY;
            this.dox = this.dragObj.x;
            this.doy = this.dragObj.y;
            this.dst.addEventListener(MouseEvent.MOUSE_MOVE, this.onMove, false, 0, true);
            this.dst.addEventListener(MouseEvent.MOUSE_UP, this.onUp, false, 0, true);
            this.dst.addEventListener(Event.DEACTIVATE, this.onUp, false, 0, true);
            this.dst.addEventListener(Event.MOUSE_LEAVE, this.onUp, false, 0, true);
        }

        private function onMove(_arg_1:MouseEvent):void
        {
            if (this.dragObj == null)
            {
                return;
            };
            var _local_2:Number = (_arg_1.stageX - this.dsx);
            var _local_3:Number = (_arg_1.stageY - this.dsy);
            if (!this.moving)
            {
                if (((_local_2 * _local_2) + (_local_3 * _local_3)) < THRESHOLD_SQ)
                {
                    return;
                };
                this.moving = true;
            };
            this.dragObj.x = (this.dox + _local_2);
            this.dragObj.y = (this.doy + _local_3);
            if (this.dragObj == this.trayBox)
            {
                this.clampTo(this.trayBox, this.hw, this.bh);
                this.layoutStrip();
                this.drawGlyph();
            }
            else
            {
                this.clampTo(this.dragObj, this.dragObj.width, this.bh);
            };
            this.updateRects();
            _arg_1.updateAfterEvent();
        }

        private function onUp(_arg_1:Event):void
        {
            var _local_2:Sprite = this.dragObj;
            var _local_3:Boolean = this.moving;
            this.endDrag();
            if (((!(_local_3)) || (_local_2 == null)))
            {
                return;
            };
            var _local_4:Object = this.opts();
            if (_local_2 == this.trayBox)
            {
                _local_4.posQaTray = {
                    "x":int(this.trayBox.x),
                    "y":int(this.trayBox.y)
                };
            }
            else
            {
                if (_local_4.posQaBtns == null)
                {
                    _local_4.posQaBtns = {};
                };
                _local_4.posQaBtns[_local_2.name] = {
                    "x":int(_local_2.x),
                    "y":int(_local_2.y)
                };
            };
            this.flush();
        }

        private function endDrag():void
        {
            if (this.dst != null)
            {
                this.dst.removeEventListener(MouseEvent.MOUSE_MOVE, this.onMove);
                this.dst.removeEventListener(MouseEvent.MOUSE_UP, this.onUp);
                this.dst.removeEventListener(Event.DEACTIVATE, this.onUp);
                this.dst.removeEventListener(Event.MOUSE_LEAVE, this.onUp);
                this.dst = null;
            };
            this.dragObj = null;
            this.moving = false;
        }


    }
}//package liteAssets.mobile

