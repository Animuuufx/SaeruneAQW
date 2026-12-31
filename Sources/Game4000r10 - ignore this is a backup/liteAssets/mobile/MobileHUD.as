// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.mobile.MobileHUD

package liteAssets.mobile
{
    import flash.display.Sprite;
    import flash.geom.Rectangle;
    import flash.filters.GlowFilter;
    import flash.geom.ColorTransform;
    import flash.display.MovieClip;
    import flash.display.Shape;
    import flash.display.Stage;
    import flash.utils.Timer;
    import __AS3__.vec.Vector;
    import flash.display.DisplayObject;
    import flash.display.Graphics;
    import flash.geom.Matrix;
    import flash.text.TextField;
    import flash.events.MouseEvent;
    import flash.display.DisplayObjectContainer;
    import flash.events.Event;
    import flash.events.TimerEvent;
    import flash.geom.Point;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import flash.text.*;
    import __AS3__.vec.*;
    import liteAssets.draw.*;
    import flash.utils.*;
    import flash.filters.*;

    public class MobileHUD extends Sprite 
    {

        private static const STAGE_W:int = 960;
        private static const LIMIT_Y:int = 500;
        private static const BASE:int = 44;
        private static const GLYPH_Y:int = 15;
        private static const DONE_W:int = 76;
        private static const DONE_H:int = 28;
        private static const JOY_X:int = 55;
        private static const JOY_Y:int = 175;
        private static const ZONE_MM:Number = 32;
        private static const ZONE_MIN:int = 260;
        private static const ZONE_MAX:int = 360;
        private static const ZONE_FLOOR:int = 120;
        private static const BAR_RECT:Rectangle = new Rectangle(347, 487, 267, 40);
        private static const CHAT_RECT:Rectangle = new Rectangle(0, 380, 380, 170);
        private static const SKILL_X:int = 890;
        private static const SKILL_Y:int = 430;
        private static const TAB_X:int = 0;
        private static const TAB_Y:int = 230;
        private static const THRESHOLD_SQ:int = 36;
        private static const INK:uint = 0xFFFFFF;
        private static const INK_ON:uint = 0xFFCC00;
        private static const OUTLINE:GlowFilter = new GlowFilter(0, 1, 3, 3, 10, 1);
        private static const GLYPH_OUTLINE:GlowFilter = new GlowFilter(0, 1, 3, 3, 8, 2);
        private static const IDENT:ColorTransform = new ColorTransform();
        private static const DARK:ColorTransform = new ColorTransform(0.8, 0.8, 0.8);
        private static const JOY_I:int = 0;
        private static const SKILLS_I:int = 1;
        private static const MOUSE_I:int = 4;
        private static const HIDE_I:int = 5;
        private static const SLIDE_MS:int = 150;
        private static var inst:MobileHUD;
        private static var zCache:Array = [];
        private static var zKey:Array = [];
        private static const FADE_MS:int = 150;
        private static const CHAR_PAGE:String = "liteAssets.draw::charPage";
        private static const WIN_CACHE_MS:int = 250;
        private static var winAt:int = -(WIN_CACHE_MS);
        private static var winVal:Boolean = false;

        private var g:MovieClip;
        private var joy:Joystick;
        private var skills:SkillCluster;
        private var tab:Sprite;
        private var tabFace:Shape;
        private var tabFill:Shape;
        private var tabHold:HoldPress;
        private var px:Number = 0;
        private var py:Number = 0;
        private var chevron:Shape;
        private var bar:Sprite;
        private var done:VolumeButton;
        private var btnS:int;
        private var gap:int;
        private var pad:int;
        private var tabW:int;
        private var tabH:int;
        private var barW:int;
        private var artOk:Boolean = false;
        private var buttons:Array = [];
        private var callbacks:Array = [];
        private var faces:Array = [];
        private var glyphs:Array = [];
        private var lbls:Array = [];
        private var kinds:Array = [];
        private var offs:Array = [];
        private var pressedIdx:int = -1;
        private var pst:Stage;
        private var timer:Timer;
        private var st:Stage;
        private var drag:Sprite;
        private var dragging:Boolean = false;
        private var sx:Number = 0;
        private var sy:Number = 0;
        private var ox:Number = 0;
        private var oy:Number = 0;
        private var editing:Boolean = false;
        private var open:Boolean = false;
        private var barP:Number = 0;
        private var slideFrom:Number = 0;
        private var slideTo:Number = 0;
        private var slideT0:int = 0;
        private var joyShown:Boolean = true;
        private var zone:Rectangle;
        private var zoneKey:Vector.<Number> = new Vector.<Number>(13, true);
        private var zoneKeyOk:Boolean = false;
        private var barCache:Rectangle;
        private var gst:Stage;
        private var vm:VirtualMouse;
        private var onTop:Boolean = false;
        private var fadeTarget:Number = 1;
        private var fadeFrom:Number = 1;
        private var fadeT0:int = 0;

        public function MobileHUD(game:MovieClip)
        {
            super();
            this.g = game;
            var k:Number = Mobile.uiScale;
            this.tabW = Math.round((Mobile.touchPx(7) * k));
            this.tabH = Math.round((Math.max(56, Mobile.touchPx(12)) * k));
            this.btnS = Math.round((Mobile.touchPx() * k));
            this.gap = Math.max(4, Math.round(((this.btnS * 4) / BASE)));
            this.pad = this.gap;
            this.btnS = Math.min(this.btnS, Math.floor((((STAGE_W - this.tabW) - (this.gap * 9)) / 6)));
            this.barW = ((this.btnS * 6) + (this.gap * 5));
            this.joy = new Joystick();
            addChild(this.joy);
            this.skills = new SkillCluster();
            addChild(this.skills);
            this.tab = new Sprite();
            this.tab.mouseChildren = false;
            this.tabFace = new Shape();
            this.tab.addChild(this.tabFace);
            this.tabFill = new Shape();
            this.tab.addChild(this.tabFill);
            this.tabHold = new HoldPress(this.tabFill);
            this.chevron = new Shape();
            this.chevron.filters = [GLYPH_OUTLINE];
            this.tab.addChild(this.chevron);
            this.artOk = (!(NativeArt.menu(false) == null));
            this.drawTab(false);
            addChild(this.tab);
            this.bar = new Sprite();
            this.bar.visible = false;
            this.drawPlate();
            addChild(this.bar);
            this.makeBtn("Joy", "joy", this.onJoyToggle);
            this.makeBtn("Skills", "skills", this.onSkillsToggle);
            this.makeBtn("Move", "move", this.onEdit);
            this.makeBtn("Reset", "reset", this.onReset);
            this.makeBtn("Mouse", "mouse", this.onMouseToggle);
            this.makeBtn("Hide", "hide", this.onCollapse);
            this.tab.addEventListener(MouseEvent.MOUSE_DOWN, this.onDragDown, false, 0, true);
            this.joy.addEventListener(MouseEvent.MOUSE_DOWN, this.onDragDown, false, 0, true);
            this.skills.addEventListener(MouseEvent.MOUSE_DOWN, this.onDragDown, false, 0, true);
            this.skills.addEventListener(Event.CHANGE, this.onSkillsCollapse, false, 0, true);
            this.skills.addEventListener(SkillCluster.HOLD_HINT, this.onSkillsHint, false, 0, true);
            this.applyPositions();
            this.applySkillsBtn();
            this.applyJoy();
            this.applyTab();
            this.drawChevron();
            this.attach(false);
            try
            {
                this.gst = this.g.stage;
                if (this.gst != null)
                {
                    this.gst.addEventListener(MouseEvent.MOUSE_DOWN, this.onStageDown, true, 0, true);
                };
                this.vm = new VirtualMouse(this.g, this.joy, (JOY_X + Joystick.PAD), (SKILL_X - this.skills.extL));
                this.vm.addEventListener(Event.CLOSE, this.onVmClose, false, 0, true);
                this.vm.addEventListener(Event.CHANGE, this.onVmMoved, false, 0, true);
                this.vm.addEventListener(VirtualMouse.MINIMIZE, this.onVmMin, false, 0, true);
                this.applyMouse();
                addEventListener(MouseEvent.MOUSE_DOWN, this.onOwnPress, false, 0, true);
                addEventListener(MouseEvent.CLICK, this.onOwnPress, false, 0, true);
                this.timer = new Timer(100);
                this.timer.addEventListener(TimerEvent.TIMER, this.onTick, false, 0, true);
                this.timer.start();
                this.onTick(null);
                inst = this;
            }
            catch(err:Error)
            {
                destroy();
                throw (err);
            };
        }

        public static function get instance():DisplayObject
        {
            return (inst);
        }

        public static function zones():Array
        {
            var _local_12:Rectangle;
            var _local_1:MobileHUD = inst;
            if (((_local_1 == null) || (_local_1.g == null)))
            {
                if (zCache.length > 0)
                {
                    zCache = [];
                };
                zKey.length = 0;
                return (zCache);
            };
            _local_1.refreshZone();
            var _local_2:Rectangle = _local_1.zone;
            var _local_3:Object = _local_1.opts();
            var _local_4:* = (_local_3.bJoyHidden == true);
            var _local_5:* = (_local_3.bSkillsHidden == true);
            var _local_6:* = (_local_3.bSkillsOff == true);
            var _local_7:Array = zKey;
            var _local_8:ActionPad = ActionPad.current;
            var _local_9:int = ((_local_8 != null) ? _local_8.ver : -1);
            if (((((((((((((((((((_local_7.length == 16) && (_local_7[15] == _local_9)) && (!(_local_2 == null))) && (_local_7[10] == _local_2.x)) && (_local_7[11] == _local_2.y)) && (_local_7[12] == _local_2.width)) && (_local_7[13] == _local_2.height)) && (_local_7[0] == _local_4)) && (_local_7[1] == _local_5)) && (_local_7[14] == _local_6)) && (_local_7[2] == (_local_1.x + _local_1.joy.x))) && (_local_7[3] == (_local_1.y + _local_1.joy.y))) && (_local_7[4] == (_local_1.x + _local_1.skills.x))) && (_local_7[5] == (_local_1.y + _local_1.skills.y))) && (_local_7[6] == _local_1.skills.extL)) && (_local_7[7] == _local_1.skills.extT)) && (_local_7[8] == _local_1.skills.extR)) && (_local_7[9] == _local_1.skills.extB)))
            {
                return (zCache);
            };
            var _local_10:Array = [];
            if (!_local_4)
            {
                _local_10.push(new Rectangle((_local_1.x + _local_2.x), (_local_1.y + _local_2.y), _local_2.width, _local_2.height));
            };
            var _local_11:Rectangle = _local_1.skills.handleRect;
            if (((!(_local_6)) && (_local_5)))
            {
                _local_10.push(new Rectangle(((_local_1.x + _local_1.skills.x) + _local_11.x), ((_local_1.y + _local_1.skills.y) + _local_11.y), _local_11.width, _local_11.height));
            }
            else
            {
                if (!_local_6)
                {
                    _local_10.push(new Rectangle(((_local_1.x + _local_1.skills.x) - _local_1.skills.extL), ((_local_1.y + _local_1.skills.y) - _local_1.skills.extT), (_local_1.skills.extL + _local_1.skills.extR), (_local_1.skills.extT + _local_1.skills.extB)));
                };
            };
            if (_local_8 != null)
            {
                for each (_local_12 in _local_8.rects)
                {
                    _local_10.push(_local_12.clone());
                };
            };
            zKey = [_local_4, _local_5, (_local_1.x + _local_1.joy.x), (_local_1.y + _local_1.joy.y), (_local_1.x + _local_1.skills.x), (_local_1.y + _local_1.skills.y), _local_1.skills.extL, _local_1.skills.extT, _local_1.skills.extR, _local_1.skills.extB, _local_2.x, _local_2.y, _local_2.width, _local_2.height, _local_6, _local_9];
            zCache = _local_10;
            return (_local_10);
        }

        public static function applyTabOption():void
        {
            if (inst != null)
            {
                inst.applyTab();
            };
        }

        public static function windowOpenCached(_arg_1:MovieClip):Boolean
        {
            if ((getTimer() - winAt) < WIN_CACHE_MS)
            {
                return (winVal);
            };
            return (windowOpenStore(_arg_1));
        }

        private static function windowOpenStore(_arg_1:MovieClip):Boolean
        {
            winVal = windowOpen(_arg_1);
            winAt = getTimer();
            return (winVal);
        }

        public static function frontGame(_arg_1:MovieClip):Boolean
        {
            var _local_2:*;
            var _local_3:Boolean;
            var _local_4:int;
            try
            {
                _local_2 = ((_arg_1.world != null) ? _arg_1.world.FG : null);
                if (((_local_2 == null) || (!(_local_2.visible))))
                {
                    return (false);
                };
                _local_3 = false;
                _local_4 = (_local_2.numChildren - 1);
                while (_local_4 >= 0)
                {
                    if (_local_2.getChildAt(_local_4).visible)
                    {
                        _local_3 = true;
                        break;
                    };
                    _local_4--;
                };
                return ((_local_3) && (!(windowOpen(_arg_1, true))));
            }
            catch(e:Error)
            {
            };
            return (false);
        }

        public static function windowOpen(g:MovieClip, skipFront:Boolean=false):Boolean
        {
            var ui:MovieClip;
            var p:MovieClip;
            var o:MovieClip;
            var i:int;
            var fg:* = undefined;
            var st:Stage;
            var hm:DisplayObject;
            var c:DisplayObject;
            try
            {
                ui = g.ui;
                p = ui.mcPopup;
                if (((((!(p == null)) && (p.visible)) && (p.currentFrame > 1)) && (!(p.currentLabel == "Idle"))))
                {
                    if (p.currentLabel != "House")
                    {
                        return (true);
                    };
                    hm = p.getChildByName("mcHouseMenu");
                    if (((!(hm == null)) && (hm.visible)))
                    {
                        return (true);
                    };
                };
                if (((!(ui.ModalStack == null)) && (ui.ModalStack.numChildren > 0)))
                {
                    return (true);
                };
                o = ui.mcOFrame;
                if ((((!(o == null)) && (o.visible)) && (!(o.currentLabel == "Init"))))
                {
                    return (true);
                };
                if (((!(ui.getChildByName("qRewardPrev") == null)) || (!(ui.getChildByName("mcStatsPanel") == null))))
                {
                    return (true);
                };
                fg = ((g.world != null) ? g.world.FG : null);
                if ((((!(skipFront)) && (!(fg == null))) && (fg.visible)))
                {
                    i = (fg.numChildren - 1);
                    while (i >= 0)
                    {
                        if (fg.getChildAt(i).visible)
                        {
                            return (true);
                        };
                        i = (i - 1);
                    };
                };
                i = (ui.numChildren - 1);
                while (i >= 0)
                {
                    c = ui.getChildAt(i);
                    if (((c is MailWindow) || (getQualifiedClassName(c) == CHAR_PAGE)))
                    {
                        return (true);
                    };
                    i = (i - 1);
                };
                st = g.stage;
                i = (st.numChildren - 1);
                while (i >= 0)
                {
                    if ((st.getChildAt(i) is VolumePanel))
                    {
                        return (true);
                    };
                    i = (i - 1);
                };
            }
            catch(e:Error)
            {
                return (false);
            };
            return (false);
        }


        public function destroy():void
        {
            if (inst == this)
            {
                inst = null;
            };
            zKey.length = 0;
            GameKeys.setActive(false);
            removeEventListener(MouseEvent.MOUSE_DOWN, this.onOwnPress);
            removeEventListener(MouseEvent.CLICK, this.onOwnPress);
            if (this.timer != null)
            {
                this.timer.stop();
                this.timer.removeEventListener(TimerEvent.TIMER, this.onTick);
                this.timer = null;
            };
            if (this.gst != null)
            {
                this.gst.removeEventListener(MouseEvent.MOUSE_DOWN, this.onStageDown, true);
                this.gst = null;
            };
            this.endDrag();
            this.releaseBtn();
            removeEventListener(Event.ENTER_FRAME, this.onSlide);
            if (this.vm != null)
            {
                this.vm.removeEventListener(Event.CLOSE, this.onVmClose);
                this.vm.removeEventListener(Event.CHANGE, this.onVmMoved);
                this.vm.removeEventListener(VirtualMouse.MINIMIZE, this.onVmMin);
                this.vm.destroy();
                this.vm = null;
            };
            this.tab.removeEventListener(MouseEvent.MOUSE_DOWN, this.onDragDown);
            this.joy.removeEventListener(MouseEvent.MOUSE_DOWN, this.onDragDown);
            this.skills.removeEventListener(MouseEvent.MOUSE_DOWN, this.onDragDown);
            this.skills.removeEventListener(Event.CHANGE, this.onSkillsCollapse);
            this.skills.removeEventListener(SkillCluster.HOLD_HINT, this.onSkillsHint);
            if (this.done != null)
            {
                this.done.removeEventListener(MouseEvent.CLICK, this.onDone);
            };
            var _local_1:int;
            while (_local_1 < this.buttons.length)
            {
                this.buttons[_local_1].removeEventListener(MouseEvent.CLICK, this.callbacks[_local_1]);
                this.buttons[_local_1].removeEventListener(MouseEvent.MOUSE_DOWN, this.onBtnPress);
                _local_1++;
            };
            this.buttons = [];
            this.callbacks = [];
            DropTray.setEditing(false);
            this.joy.destroy();
            this.skills.destroy();
            if (parent != null)
            {
                parent.removeChild(this);
            };
            this.g = null;
        }

        private function opts():Object
        {
            var _local_1:Object = this.g.litePreference.data;
            if (_local_1.dOptions == null)
            {
                _local_1.dOptions = {};
            };
            return (_local_1.dOptions);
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

        private function drawTab(_arg_1:Boolean):void
        {
            NativeArt.menuFace(this.tabFace.graphics, this.tabW, this.tabH, _arg_1);
            this.tabFace.transform.colorTransform = ((_arg_1) ? DARK : IDENT);
        }

        private function drawPlate():void
        {
            var _local_1:Graphics = this.bar.graphics;
            _local_1.clear();
            var _local_2:Number = (this.barW + (this.pad * 2));
            var _local_3:Number = (this.btnS + (this.pad * 2));
            var _local_4:Number = (this.pad * 3);
            var _local_5:Matrix = new Matrix();
            _local_5.createGradientBox(_local_2, _local_3, (Math.PI / 2), -(this.pad), -(this.pad));
            _local_1.lineStyle(1, 0, 1, true);
            _local_1.beginGradientFill(GradientType.LINEAR, [0x181818, 0x292929], [0.96, 0.96], [0, 0xFF], _local_5);
            _local_1.drawRoundRect(-(this.pad), -(this.pad), _local_2, _local_3, _local_4, _local_4);
            _local_1.endFill();
            _local_1.lineStyle(1, 0x535353, 1, true);
            _local_1.moveTo((-(this.pad) + (_local_4 / 2)), (-(this.pad) + 1.5));
            _local_1.lineTo(((-(this.pad) + _local_2) - (_local_4 / 2)), (-(this.pad) + 1.5));
        }

        private function makeBtn(_arg_1:String, _arg_2:String, _arg_3:Function):void
        {
            var _local_4:int = this.buttons.length;
            var _local_5:Sprite = new Sprite();
            _local_5.mouseChildren = false;
            var _local_6:Shape = new Shape();
            _local_5.addChild(_local_6);
            var _local_7:Shape = new Shape();
            _local_7.x = (BASE / 2);
            _local_7.filters = [GLYPH_OUTLINE];
            _local_5.addChild(_local_7);
            var _local_8:TextField = MailArt.tf(10, 0xFFFFFF, true);
            _local_8.filters = [OUTLINE];
            _local_8.text = _arg_1;
            _local_8.x = Math.round(((BASE - _local_8.width) / 2));
            _local_5.addChild(_local_8);
            _local_5.scaleX = (_local_5.scaleY = (this.btnS / BASE));
            _local_5.x = (_local_4 * (this.btnS + this.gap));
            _local_5.addEventListener(MouseEvent.CLICK, _arg_3, false, 0, true);
            _local_5.addEventListener(MouseEvent.MOUSE_DOWN, this.onBtnPress, false, 0, true);
            this.callbacks.push(_arg_3);
            this.buttons.push(_local_5);
            this.faces.push(_local_6);
            this.glyphs.push(_local_7);
            this.lbls.push(_local_8);
            this.kinds.push(_arg_2);
            this.offs.push(false);
            this.bar.addChild(_local_5);
            this.drawBtn(_local_4);
        }

        private function setOff(_arg_1:int, _arg_2:Boolean):void
        {
            this.offs[_arg_1] = _arg_2;
            this.drawBtn(_arg_1);
        }

        private function drawBtn(_arg_1:int):void
        {
            var _local_2:* = (_arg_1 == this.pressedIdx);
            var _local_3:Shape = this.faces[_arg_1];
            var _local_4:Shape = this.glyphs[_arg_1];
            var _local_5:TextField = this.lbls[_arg_1];
            var _local_6:int = ((_local_2) ? 1 : 0);
            NativeArt.menuFace(_local_3.graphics, BASE, BASE, _local_2);
            _local_3.transform.colorTransform = ((_local_2) ? DARK : IDENT);
            this.drawGlyph(_arg_1, ((_local_2) ? INK_ON : INK));
            _local_4.y = (GLYPH_Y + _local_6);
            _local_5.y = (((BASE - _local_5.height) - 1) + _local_6);
            _local_4.alpha = ((this.offs[_arg_1]) ? 0.35 : 1);
            _local_5.alpha = ((this.offs[_arg_1]) ? 0.5 : 1);
        }

        private function drawGlyph(_arg_1:int, _arg_2:uint):void
        {
            var _local_5:Number;
            var _local_6:Number;
            var _local_7:int;
            var _local_8:Number;
            var _local_9:int;
            var _local_3:Graphics = Shape(this.glyphs[_arg_1]).graphics;
            _local_3.clear();
            var _local_4:String = this.kinds[_arg_1];
            if (_local_4 == "joy")
            {
                _local_3.beginFill(_arg_2);
                _local_3.drawEllipse(-9, 4, 18, 6);
                _local_3.endFill();
                _local_3.lineStyle(2.5, _arg_2, 1, true, LineScaleMode.NORMAL, CapsStyle.ROUND);
                _local_3.moveTo(0, 6);
                _local_3.lineTo(0, -2);
                _local_3.lineStyle();
                _local_3.beginFill(_arg_2);
                _local_3.drawCircle(0, -5, 4.5);
                _local_3.endFill();
            }
            else
            {
                if (_local_4 == "skills")
                {
                    _local_3.beginFill(_arg_2);
                    _local_3.drawRoundRect(-9, -9, 8, 8, 3, 3);
                    _local_3.drawRoundRect(1, -9, 8, 8, 3, 3);
                    _local_3.drawRoundRect(-9, 1, 8, 8, 3, 3);
                    _local_3.drawRoundRect(1, 1, 8, 8, 3, 3);
                    _local_3.endFill();
                }
                else
                {
                    if (_local_4 == "move")
                    {
                        _local_3.lineStyle(2, _arg_2, 1, true, LineScaleMode.NORMAL, CapsStyle.ROUND);
                        _local_3.moveTo(-6, 0);
                        _local_3.lineTo(6, 0);
                        _local_3.moveTo(0, -6);
                        _local_3.lineTo(0, 6);
                        _local_3.lineStyle();
                        _local_3.beginFill(_arg_2);
                        this.arrowHead(_local_3, 0, -10, 0, 1);
                        this.arrowHead(_local_3, 0, 10, 0, -1);
                        this.arrowHead(_local_3, -10, 0, 1, 0);
                        this.arrowHead(_local_3, 10, 0, -1, 0);
                        _local_3.endFill();
                    }
                    else
                    {
                        if (_local_4 == "reset")
                        {
                            _local_5 = ((-70 * Math.PI) / 180);
                            _local_6 = ((220 * Math.PI) / 180);
                            _local_3.lineStyle(2, _arg_2, 1, true, LineScaleMode.NORMAL, CapsStyle.ROUND);
                            _local_3.moveTo((7 * Math.cos(_local_5)), (7 * Math.sin(_local_5)));
                            _local_7 = 1;
                            while (_local_7 <= 18)
                            {
                                _local_8 = (_local_5 + (((_local_6 - _local_5) * _local_7) / 18));
                                _local_3.lineTo((7 * Math.cos(_local_8)), (7 * Math.sin(_local_8)));
                                _local_7++;
                            };
                            _local_3.lineStyle();
                            _local_3.beginFill(_arg_2);
                            this.arrowHead(_local_3, ((7 * Math.cos(_local_5)) + (4.5 * Math.sin(_local_5))), ((7 * Math.sin(_local_5)) - (4.5 * Math.cos(_local_5))), -(Math.sin(_local_5)), Math.cos(_local_5));
                            _local_3.endFill();
                        }
                        else
                        {
                            if (_local_4 == "mouse")
                            {
                                _local_3.lineStyle(2, _arg_2, 1, true, LineScaleMode.NORMAL, CapsStyle.ROUND, JointStyle.ROUND);
                                _local_3.drawRoundRect(-6.5, -9, 13, 19, 12, 12);
                                _local_3.moveTo(-6.5, -1.5);
                                _local_3.lineTo(6.5, -1.5);
                                _local_3.moveTo(0, -9);
                                _local_3.lineTo(0, -6.5);
                                _local_3.lineStyle();
                                _local_3.beginFill(_arg_2);
                                _local_3.drawRoundRect(-1.5, -6.5, 3, 4.5, 3, 3);
                                _local_3.endFill();
                            }
                            else
                            {
                                _local_9 = ((this.rightSide()) ? -1 : 1);
                                _local_3.lineStyle(2.5, _arg_2, 1, true, LineScaleMode.NORMAL, CapsStyle.ROUND, JointStyle.ROUND);
                                _local_3.moveTo(0, -7);
                                _local_3.lineTo((6 * _local_9), 0);
                                _local_3.lineTo(0, 7);
                                _local_3.moveTo((-6 * _local_9), -7);
                                _local_3.lineTo(0, 0);
                                _local_3.lineTo((-6 * _local_9), 7);
                            };
                        };
                    };
                };
            };
        }

        private function arrowHead(_arg_1:Graphics, _arg_2:Number, _arg_3:Number, _arg_4:Number, _arg_5:Number):void
        {
            _arg_1.moveTo(_arg_2, _arg_3);
            _arg_1.lineTo(((_arg_2 + (_arg_4 * 4.5)) - (_arg_5 * 4)), ((_arg_3 + (_arg_5 * 4.5)) + (_arg_4 * 4)));
            _arg_1.lineTo(((_arg_2 + (_arg_4 * 4.5)) + (_arg_5 * 4)), ((_arg_3 + (_arg_5 * 4.5)) - (_arg_4 * 4)));
            _arg_1.lineTo(_arg_2, _arg_3);
        }

        private function onBtnPress(_arg_1:MouseEvent):void
        {
            this.releaseBtn();
            this.pressedIdx = this.buttons.indexOf(_arg_1.currentTarget);
            if (this.pressedIdx < 0)
            {
                return;
            };
            this.drawBtn(this.pressedIdx);
            this.pst = Sprite(_arg_1.currentTarget).stage;
            if (this.pst != null)
            {
                this.pst.addEventListener(MouseEvent.MOUSE_UP, this.onBtnRelease, false, 0, true);
            };
        }

        private function onBtnRelease(_arg_1:MouseEvent):void
        {
            this.releaseBtn();
        }

        private function releaseBtn():void
        {
            if (this.pst != null)
            {
                this.pst.removeEventListener(MouseEvent.MOUSE_UP, this.onBtnRelease);
                this.pst = null;
            };
            var _local_1:int = this.pressedIdx;
            this.pressedIdx = -1;
            if (((_local_1 >= 0) && (_local_1 < this.buttons.length)))
            {
                this.drawBtn(_local_1);
            };
        }

        private function applyPositions():void
        {
            var _local_1:Object = this.opts();
            var _local_2:Object = _local_1.posJoy;
            this.joy.x = (((!(_local_2 == null)) && (!(_local_2.x == null))) ? Number(_local_2.x) : JOY_X);
            this.joy.y = (((!(_local_2 == null)) && (!(_local_2.y == null))) ? Number(_local_2.y) : JOY_Y);
            _local_2 = _local_1.posMobileTab;
            this.tab.x = (((!(_local_2 == null)) && (!(_local_2.x == null))) ? Number(_local_2.x) : TAB_X);
            this.tab.y = (((!(_local_2 == null)) && (!(_local_2.y == null))) ? Number(_local_2.y) : TAB_Y);
            _local_2 = _local_1.posSkills;
            this.skills.x = (((!(_local_2 == null)) && (!(_local_2.x == null))) ? Number(_local_2.x) : SKILL_X);
            this.skills.y = (((!(_local_2 == null)) && (!(_local_2.y == null))) ? Number(_local_2.y) : SKILL_Y);
            this.clampJoy();
            this.clampSkills();
            this.clampTab();
            this.placeBar();
            this.refreshZone();
        }

        private function zoneSame():Boolean
        {
            var _local_1:Vector.<Number> = this.zoneKey;
            var _local_2:Boolean = this.zoneKeyOk;
            this.zoneKeyOk = true;
            _local_2 = ((this.zset(_local_1, 0, this.joy.x)) && (_local_2));
            _local_2 = ((this.zset(_local_1, 1, this.joy.y)) && (_local_2));
            _local_2 = ((this.zset(_local_1, 2, this.skills.x)) && (_local_2));
            _local_2 = ((this.zset(_local_1, 3, this.skills.y)) && (_local_2));
            _local_2 = ((this.zset(_local_1, 4, this.skills.extL)) && (_local_2));
            _local_2 = ((this.zset(_local_1, 5, this.skills.extT)) && (_local_2));
            _local_2 = ((this.zset(_local_1, 6, this.skills.extR)) && (_local_2));
            _local_2 = ((this.zset(_local_1, 7, this.skills.extB)) && (_local_2));
            _local_2 = ((this.zset(_local_1, 8, this.tab.x)) && (_local_2));
            _local_2 = ((this.zset(_local_1, 9, this.tab.y)) && (_local_2));
            _local_2 = ((this.zset(_local_1, 10, ((this.opts().bSkillsHidden == true) ? 1 : 0))) && (_local_2));
            _local_2 = ((this.zset(_local_1, 11, ((this.tab.visible) ? 1 : 0))) && (_local_2));
            return ((this.zset(_local_1, 12, ((this.opts().bSkillsOff == true) ? 1 : 0))) && (_local_2));
        }

        private function zset(_arg_1:Vector.<Number>, _arg_2:int, _arg_3:Number):Boolean
        {
            if (_arg_1[_arg_2] == _arg_3)
            {
                return (true);
            };
            _arg_1[_arg_2] = _arg_3;
            return (false);
        }

        private function refreshZone():void
        {
            if (this.zoneSame())
            {
                return;
            };
            this.barCache = null;
            var _local_1:Number = Mobile.physPx(ZONE_MM);
            _local_1 = (((_local_1 > 0) ? Math.max(ZONE_MIN, Math.min(ZONE_MAX, _local_1)) : ZONE_MIN) * Mobile.uiScale);
            var _local_2:Number = (this.joy.x + (Joystick.PAD / 2));
            var _local_3:Number = (this.joy.y + (Joystick.PAD / 2));
            var _local_4:Rectangle = new Rectangle(Math.max(0, Math.min((STAGE_W - _local_1), (_local_2 - (_local_1 / 2)))), Math.max(0, Math.min((LIMIT_Y - _local_1), (_local_3 - (_local_1 / 2)))), _local_1, _local_1);
            var _local_5:Rectangle = this.skills.handleRect;
            var _local_6:* = (!(this.opts().bSkillsOff == true));
            if (((_local_6) && (this.opts().bSkillsHidden == true)))
            {
                _local_4 = this.cutZone(_local_4, new Rectangle((this.skills.x + _local_5.x), (this.skills.y + _local_5.y), _local_5.width, _local_5.height), _local_2, _local_3);
            }
            else
            {
                if (_local_6)
                {
                    _local_4 = this.cutZone(_local_4, new Rectangle((this.skills.x - this.skills.extL), (this.skills.y - this.skills.extT), (this.skills.extL + this.skills.extR), (this.skills.extT + this.skills.extB)), _local_2, _local_3);
                };
            };
            if (this.tab.visible)
            {
                _local_4 = this.cutZone(_local_4, new Rectangle(this.tab.x, this.tab.y, this.tabW, this.tabH), _local_2, _local_3);
            };
            _local_4 = this.cutZone(_local_4, this.barRect(), _local_2, _local_3);
            _local_4 = this.cutZone(_local_4, CHAT_RECT, _local_2, _local_3);
            if (((!(this.zone == null)) && (this.zone.equals(_local_4))))
            {
                return;
            };
            this.zone = _local_4;
            this.joy.setZone(new Rectangle((_local_4.x - this.joy.x), (_local_4.y - this.joy.y), _local_4.width, _local_4.height));
        }

        private function barRect():Rectangle
        {
            var _local_1:DisplayObjectContainer;
            var _local_2:DisplayObject;
            var _local_3:DisplayObject;
            var _local_4:Rectangle;
            if (this.barCache != null)
            {
                return (this.barCache);
            };
            this.barCache = BAR_RECT;
            try
            {
                _local_1 = (this.g.ui.mcInterface.actBar as DisplayObjectContainer);
                _local_2 = _local_1.getChildByName("blank0");
                _local_3 = _local_1.getChildByName("blank5");
                if (((!(_local_2 == null)) && (!(_local_3 == null))))
                {
                    _local_4 = _local_2.getBounds(this).union(_local_3.getBounds(this));
                    if (((_local_4.width > 0) && (_local_4.top > 300)))
                    {
                        this.barCache = _local_4;
                    };
                };
            }
            catch(e:Error)
            {
            };
            return (this.barCache);
        }

        private function cutZone(_arg_1:Rectangle, _arg_2:Rectangle, _arg_3:Number, _arg_4:Number):Rectangle
        {
            var _local_7:Rectangle;
            if (!_arg_1.intersects(_arg_2))
            {
                return (_arg_1);
            };
            var _local_5:Rectangle = _arg_1;
            var _local_6:Number = -1;
            var _local_8:Array = [];
            if (_arg_2.left > _arg_3)
            {
                _local_8.push(new Rectangle(_arg_1.x, _arg_1.y, (_arg_2.left - _arg_1.x), _arg_1.height));
            };
            if (_arg_2.right < _arg_3)
            {
                _local_8.push(new Rectangle(_arg_2.right, _arg_1.y, (_arg_1.right - _arg_2.right), _arg_1.height));
            };
            if (_arg_2.top > _arg_4)
            {
                _local_8.push(new Rectangle(_arg_1.x, _arg_1.y, _arg_1.width, (_arg_2.top - _arg_1.y)));
            };
            if (_arg_2.bottom < _arg_4)
            {
                _local_8.push(new Rectangle(_arg_1.x, _arg_2.bottom, _arg_1.width, (_arg_1.bottom - _arg_2.bottom)));
            };
            for each (_local_7 in _local_8)
            {
                if ((((_local_7.width >= ZONE_FLOOR) && (_local_7.height >= ZONE_FLOOR)) && ((_local_7.width * _local_7.height) > _local_6)))
                {
                    _local_6 = (_local_7.width * _local_7.height);
                    _local_5 = _local_7;
                };
            };
            return (_local_5);
        }

        private function clampJoy():void
        {
            this.joy.x = Math.round(Math.max(0, Math.min((STAGE_W - Joystick.PAD), this.joy.x)));
            this.joy.y = Math.round(Math.max(0, Math.min((LIMIT_Y - Joystick.PAD), this.joy.y)));
        }

        private function clampSkills():void
        {
            this.skills.x = Math.round(Math.max(this.skills.extL, Math.min((STAGE_W - this.skills.extR), this.skills.x)));
            this.skills.y = Math.round(Math.max(this.skills.extT, Math.min((LIMIT_Y - this.skills.extB), this.skills.y)));
        }

        private function clampTab():void
        {
            this.tab.x = Math.round(Math.max(0, Math.min((STAGE_W - this.tabW), this.tab.x)));
            this.tab.y = Math.round(Math.max(0, Math.min((LIMIT_Y - this.tabH), this.tab.y)));
        }

        private function rightSide():Boolean
        {
            return (this.tab.x < (STAGE_W / 2));
        }

        private function placeBar():void
        {
            var _local_1:Number = Math.max(this.pad, Math.min((this.tab.y + ((this.tabH - this.btnS) / 2)), ((LIMIT_Y - this.btnS) - this.pad)));
            var _local_2:int = ((this.rightSide()) ? 1 : -1);
            var _local_3:Number = ((this.rightSide()) ? (((this.tab.x + this.tabW) + this.gap) + this.pad) : (((this.tab.x - this.gap) - this.pad) - this.barW));
            _local_3 = Math.max(this.pad, Math.min(((STAGE_W - this.barW) - this.pad), _local_3));
            this.bar.x = (_local_3 - ((_local_2 * (1 - this.barP)) * (this.btnS + this.tabW)));
            this.bar.y = _local_1;
            this.bar.alpha = this.barP;
            this.bar.visible = (this.barP > 0);
        }

        private function drawChevron():void
        {
            var _local_1:Graphics = this.chevron.graphics;
            _local_1.clear();
            var _local_2:Number = Math.min((this.tabW / 28), (this.tabH / 56));
            _local_1.lineStyle((3 * _local_2), INK, 1, true, LineScaleMode.NORMAL, CapsStyle.ROUND, JointStyle.ROUND);
            var _local_3:* = (!(this.rightSide() == this.open));
            var _local_4:Number = (this.tabW / 2);
            var _local_5:Number = (this.tabH / 2);
            var _local_6:Number = (((_local_3) ? 1 : -1) * _local_2);
            _local_1.moveTo((_local_4 - (4 * _local_6)), (_local_5 - (9 * _local_2)));
            _local_1.lineTo((_local_4 + (4 * _local_6)), _local_5);
            _local_1.lineTo((_local_4 - (4 * _local_6)), (_local_5 + (9 * _local_2)));
            if (this.buttons.length > HIDE_I)
            {
                this.drawBtn(HIDE_I);
            };
        }

        private function applyTab():void
        {
            var _local_1:* = (this.opts().bTabHidden == true);
            if (((_local_1) && (this.open)))
            {
                this.setOpen(false);
            };
            this.tab.visible = (!(_local_1));
            this.refreshZone();
        }

        private function applyJoy():void
        {
            var _local_1:* = (this.opts().bJoyHidden == true);
            this.setOff(JOY_I, _local_1);
            if (((_local_1) && (!(this.editing))))
            {
                if (this.joyShown)
                {
                    this.joy.release();
                };
                this.joyShown = false;
                this.joy.visible = false;
            }
            else
            {
                this.joyShown = true;
                this.joy.visible = true;
                this.onTick(null);
            };
        }

        private function blocked():Boolean
        {
            var f:* = undefined;
            var w:* = undefined;
            try
            {
                f = this.g.stage.focus;
                if ((f is TextField))
                {
                    return (true);
                };
                w = this.g.world;
                if (((w == null) || (w.bitWalk == false)))
                {
                    return (true);
                };
            }
            catch(e:Error)
            {
                return (true);
            };
            return (false);
        }

        private function fadeHud(_arg_1:Boolean):void
        {
            var _local_2:Number = ((_arg_1) ? 1 : 0);
            if (_local_2 == this.fadeTarget)
            {
                return;
            };
            if (!_arg_1)
            {
                this.endDrag();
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

        private function onTick(_arg_1:TimerEvent):void
        {
            if (this.g == null)
            {
                return;
            };
            var _local_2:Boolean = windowOpenStore(this.g);
            var _local_3:Boolean = (((!(this.editing)) && (_local_2)) && (frontGame(this.g)));
            if (_local_3 != this.onTop)
            {
                this.attach(_local_3);
            };
            GameKeys.setActive(_local_3, this, this.g);
            var _local_4:Boolean = (((!(this.editing)) && (_local_2)) && (!(_local_3)));
            this.fadeHud((!(_local_4)));
            var _local_5:Boolean = ((!(this.gst == null)) && (this.gst.focus is TextField));
            var _local_6:Boolean = (((!(_local_4)) && (!(_local_3))) && (!(this.blocked())));
            this.skills.collapsed = ((!(this.editing)) && (this.opts().bSkillsHidden == true));
            this.skills.shown = ((this.editing) || ((_local_6) && (!(this.opts().bSkillsOff == true))));
            this.refreshZone();
            var _local_7:Boolean = ((((_local_3) && (GameKeys.controlsOn)) && (!(_local_5))) || ((!(this.opts().bJoyHidden == true)) && ((_local_6) || (((this.joy.pressed) && (!(_local_4))) && (!(_local_5))))));
            if (this.editing)
            {
                _local_7 = true;
            };
            if (_local_7 == this.joy.visible)
            {
                return;
            };
            if (!_local_7)
            {
                this.joy.release();
            };
            this.joy.visible = _local_7;
            this.joyShown = _local_7;
        }

        private function attach(top:Boolean):void
        {
            var uiC:MovieClip;
            this.onTop = top;
            if (top)
            {
                this.g.addChild(this);
                return;
            };
            uiC = this.g.ui;
            try
            {
                uiC.addChildAt(this, uiC.getChildIndex(uiC.mcInterface));
            }
            catch(e:Error)
            {
                uiC.addChild(this);
            };
        }

        private function onOwnPress(_arg_1:MouseEvent):void
        {
            if (GameKeys.active)
            {
                _arg_1.stopPropagation();
            };
        }

        private function onStageDown(_arg_1:MouseEvent):void
        {
            if (((this.g == null) || (this.gst == null)))
            {
                return;
            };
            var _local_2:* = this.gst.focus;
            if (!(_local_2 is TextField))
            {
                return;
            };
            var _local_3:* = _arg_1.target;
            if ((_local_3 is TextField))
            {
                return;
            };
            if (((!(_local_3 is DisplayObject)) || (!(this.g.contains(DisplayObject(_local_3))))))
            {
                return;
            };
            var _local_4:* = _local_2.parent;
            if ((((!(_local_4 == null)) && (_local_3 is DisplayObject)) && (_local_4.contains(_local_3))))
            {
                return;
            };
            this.gst.focus = null;
        }

        private function onDragDown(_arg_1:MouseEvent):void
        {
            if (((!(this.editing)) && (!(_arg_1.currentTarget == this.tab))))
            {
                return;
            };
            this.endDrag();
            this.drag = Sprite(_arg_1.currentTarget);
            if (this.drag == this.tab)
            {
                this.drawTab(true);
            };
            this.dragging = false;
            this.sx = (this.px = _arg_1.stageX);
            this.sy = (this.py = _arg_1.stageY);
            this.ox = this.drag.x;
            this.oy = this.drag.y;
            this.st = this.drag.stage;
            this.st.addEventListener(MouseEvent.MOUSE_MOVE, this.onDragMove, false, 0, true);
            this.st.addEventListener(MouseEvent.MOUSE_UP, this.onDragUp, false, 0, true);
            this.st.addEventListener(Event.DEACTIVATE, this.onDragLost, false, 0, true);
            this.st.addEventListener(Event.MOUSE_LEAVE, this.onDragLost, false, 0, true);
            if ((((this.drag == this.tab) && (!(this.editing))) && (!(this.open))))
            {
                this.tabHold.start(this.tabW, this.tabH, this.onTabHoldDone);
            };
        }

        private function onTabHoldDone():void
        {
            var _local_1:Boolean = ((this.drag == this.tab) && (this.tab.hitTestPoint(this.px, this.py, true)));
            this.endDrag();
            if (_local_1)
            {
                this.setOpen(true);
            };
        }

        private function onDragMove(_arg_1:MouseEvent):void
        {
            this.px = _arg_1.stageX;
            this.py = _arg_1.stageY;
            if (this.drag == null)
            {
                return;
            };
            if (((this.tabHold.active) && (!(this.tab.hitTestPoint(this.px, this.py, true)))))
            {
                this.tabHold.stop();
            };
            var _local_2:Number = (_arg_1.stageX - this.sx);
            var _local_3:Number = (_arg_1.stageY - this.sy);
            if (!this.dragging)
            {
                if (((!(this.editing)) || (((_local_2 * _local_2) + (_local_3 * _local_3)) < THRESHOLD_SQ)))
                {
                    return;
                };
                this.dragging = true;
            };
            this.drag.x = (this.ox + _local_2);
            this.drag.y = (this.oy + _local_3);
            if (this.drag == this.tab)
            {
                this.clampTab();
                this.placeBar();
                this.drawChevron();
            }
            else
            {
                if (this.drag == this.skills)
                {
                    this.clampSkills();
                }
                else
                {
                    this.clampJoy();
                };
            };
            this.refreshZone();
            _arg_1.updateAfterEvent();
        }

        private function onDragUp(_arg_1:MouseEvent):void
        {
            var _local_2:Sprite = this.drag;
            var _local_3:Boolean = this.dragging;
            this.endDrag();
            if (_local_3)
            {
                this.savePos(_local_2);
            }
            else
            {
                if (((_local_2 == this.tab) && (!(this.editing))))
                {
                    if (this.open)
                    {
                        this.setOpen(false);
                    }
                    else
                    {
                        if (this.tab.hitTestPoint(_arg_1.stageX, _arg_1.stageY, true))
                        {
                            this.hint("Hold to open", this.tab.localToGlobal(new Point((this.tabW + 50), ((this.tabH / 2) + 22))));
                        };
                    };
                };
            };
        }

        private function onDragLost(_arg_1:Event):void
        {
            var _local_2:Sprite = this.drag;
            var _local_3:Boolean = this.dragging;
            this.endDrag();
            if (_local_3)
            {
                this.savePos(_local_2);
            };
        }

        private function savePos(_arg_1:Sprite):void
        {
            var _local_2:Object = this.opts();
            if (_arg_1 == this.tab)
            {
                _local_2.posMobileTab = {
                    "x":int(this.tab.x),
                    "y":int(this.tab.y)
                };
            }
            else
            {
                if (_arg_1 == this.skills)
                {
                    _local_2.posSkills = {
                        "x":int(this.skills.x),
                        "y":int(this.skills.y)
                    };
                }
                else
                {
                    _local_2.posJoy = {
                        "x":int(this.joy.x),
                        "y":int(this.joy.y)
                    };
                };
            };
            this.flush();
        }

        private function onSkillsHint(_arg_1:Event):void
        {
            var _local_2:Rectangle = this.skills.handleRect;
            this.hint("Hold to collapse", this.skills.localToGlobal(new Point(((_local_2.x + (_local_2.width / 2)) - 45), (_local_2.y + 6))));
        }

        private function hint(_arg_1:String, _arg_2:Point):void
        {
            var _local_3:MovieClip;
            try
            {
                _local_3 = (this.g.ui.ToolTip as MovieClip);
                _local_3.openWith({
                    "str":_arg_1,
                    "fromlocal":_local_3.parent.globalToLocal(_arg_2),
                    "closein":1500
                });
            }
            catch(err:Error)
            {
            };
        }

        private function endDrag():void
        {
            this.tabHold.stop();
            if (this.st != null)
            {
                this.st.removeEventListener(MouseEvent.MOUSE_MOVE, this.onDragMove);
                this.st.removeEventListener(MouseEvent.MOUSE_UP, this.onDragUp);
                this.st.removeEventListener(Event.DEACTIVATE, this.onDragLost);
                this.st.removeEventListener(Event.MOUSE_LEAVE, this.onDragLost);
                this.st = null;
            };
            if (this.drag == this.tab)
            {
                this.drawTab(false);
            };
            this.drag = null;
            this.dragging = false;
        }

        private function setOpen(_arg_1:Boolean):void
        {
            var _local_2:int;
            if (((this.open == _arg_1) && (this.barP == ((_arg_1) ? 1 : 0))))
            {
                return;
            };
            this.open = _arg_1;
            this.slideFrom = this.barP;
            this.slideTo = ((_arg_1) ? 1 : 0);
            this.slideT0 = getTimer();
            if (((!(this.artOk)) && (!(NativeArt.menu(false) == null))))
            {
                this.artOk = true;
                this.drawTab((this.drag == this.tab));
                _local_2 = 0;
                while (_local_2 < this.buttons.length)
                {
                    this.drawBtn(_local_2);
                    _local_2++;
                };
            };
            this.drawChevron();
            addEventListener(Event.ENTER_FRAME, this.onSlide, false, 0, true);
        }

        private function onSlide(_arg_1:Event):void
        {
            var _local_2:Number = Math.min(1, ((getTimer() - this.slideT0) / SLIDE_MS));
            this.barP = (this.slideFrom + ((this.slideTo - this.slideFrom) * _local_2));
            this.placeBar();
            if (_local_2 >= 1)
            {
                removeEventListener(Event.ENTER_FRAME, this.onSlide);
            };
        }

        private function onJoyToggle(_arg_1:MouseEvent):void
        {
            var _local_2:Object = this.opts();
            _local_2.bJoyHidden = (!(_local_2.bJoyHidden == true));
            this.flush();
            this.applyJoy();
        }

        private function applySkillsBtn():void
        {
            this.setOff(SKILLS_I, (this.opts().bSkillsOff == true));
        }

        private function onSkillsToggle(_arg_1:MouseEvent):void
        {
            var _local_2:Object = this.opts();
            _local_2.bSkillsOff = (!(_local_2.bSkillsOff == true));
            this.flush();
            this.applySkillsBtn();
            this.onTick(null);
        }

        private function onSkillsCollapse(_arg_1:Event):void
        {
            var _local_2:Object = this.opts();
            _local_2.bSkillsHidden = (!(_local_2.bSkillsHidden == true));
            this.flush();
            this.onTick(null);
        }

        private function onEdit(_arg_1:MouseEvent):void
        {
            this.setEditing(true);
        }

        private function setEditing(_arg_1:Boolean):void
        {
            this.editing = _arg_1;
            this.joy.editing = _arg_1;
            this.skills.editing = _arg_1;
            ActionPad.setEditing(_arg_1);
            DropTray.setEditing(_arg_1);
            if (((_arg_1) && (this.done == null)))
            {
                this.done = new VolumeButton(DONE_W, DONE_H, "Done");
                this.done.scaleX = (this.done.scaleY = (Mobile.touchPx(7) / DONE_H));
                this.done.x = Math.round(((STAGE_W - (DONE_W * this.done.scaleX)) / 2));
                this.done.y = 10;
                this.done.addEventListener(MouseEvent.CLICK, this.onDone, false, 0, true);
                addChild(this.done);
            };
            if (this.done != null)
            {
                this.done.visible = _arg_1;
            };
            if (_arg_1)
            {
                this.setOpen(false);
            };
            this.applyJoy();
            this.onTick(null);
        }

        private function onDone(_arg_1:MouseEvent):void
        {
            this.setEditing(false);
        }

        private function onReset(_arg_1:MouseEvent):void
        {
            var _local_2:Object = this.opts();
            delete _local_2.posJoy;
            delete _local_2.posSkills;
            delete _local_2.posMobileTab;
            delete _local_2.posDrops;
            delete _local_2.posVMouse;
            delete _local_2.posQaTray;
            delete _local_2.posQaBtns;
            _local_2.bJoyHidden = false;
            _local_2.bSkillsHidden = false;
            _local_2.bSkillsOff = false;
            _local_2.bVMouseMin = false;
            this.flush();
            DropTray.resetPos();
            ActionPad.resetPositions();
            this.applyPositions();
            this.drawChevron();
            this.applySkillsBtn();
            this.onTick(null);
            this.applyJoy();
            if (this.vm != null)
            {
                this.vm.minimized = false;
                this.vm.place(null);
            };
        }

        private function applyMouse():void
        {
            var _local_1:* = (this.opts().bVMouse == true);
            if (_local_1)
            {
                this.vm.open(this.opts().posVMouse, (this.opts().bVMouseMin == true));
            }
            else
            {
                this.vm.close();
            };
            this.setOff(MOUSE_I, (!(this.vm.isOpen)));
        }

        private function onMouseToggle(_arg_1:MouseEvent):void
        {
            var _local_2:Object = this.opts();
            _local_2.bVMouse = (!(_local_2.bVMouse == true));
            this.flush();
            this.applyMouse();
            if (this.vm.isOpen)
            {
                this.setOpen(false);
            };
        }

        private function onVmClose(_arg_1:Event):void
        {
            this.opts().bVMouse = false;
            this.flush();
            this.applyMouse();
        }

        private function onVmMoved(_arg_1:Event):void
        {
            var _local_2:Object = this.vm.pos;
            if (_local_2 == null)
            {
                return;
            };
            this.opts().posVMouse = _local_2;
            this.flush();
        }

        private function onVmMin(_arg_1:Event):void
        {
            var _local_2:Object = this.opts();
            _local_2.bVMouseMin = this.vm.minimized;
            var _local_3:Object = this.vm.pos;
            if (((!(_local_2.posVMouse == null)) && (!(_local_3 == null))))
            {
                _local_2.posVMouse = _local_3;
            };
            this.flush();
        }

        private function onCollapse(_arg_1:MouseEvent):void
        {
            this.setOpen(false);
        }


    }
}//package liteAssets.mobile

