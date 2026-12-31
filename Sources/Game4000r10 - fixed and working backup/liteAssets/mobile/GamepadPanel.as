// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.mobile.GamepadPanel

package liteAssets.mobile
{
    import flash.display.Sprite;
    import flash.display.MovieClip;
    import flash.text.TextField;
    import flash.filters.DropShadowFilter;
    import flash.events.Event;
    import flash.events.KeyboardEvent;
    import flash.events.MouseEvent;
    import flash.display.Shape;
    import flash.display.Graphics;
    import flash.geom.Matrix;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import flash.ui.*;
    import liteAssets.draw.*;
    import flash.utils.*;
    import flash.filters.*;

    public class GamepadPanel extends Sprite 
    {

        private static const NAMES:Array = ["Auto Attack", "Skill 1", "Skill 2", "Skill 3", "Skill 4", "Potion", "Target Monster", "Cancel Target", "Options", "Inventory", "Dash"];
        private static const ROWS:int = 6;
        private static const W:int = 534;
        private static const OUT:int = 16;
        private static const TOP_Y:int = 44;
        private static const WELL_PAD:int = 8;
        private static const COL_GAP:int = 18;
        private static const ROW_H:int = 38;
        private static const PILL_W:int = 92;
        private static const PILL_H:int = 28;
        private static const BTN_W:int = 112;
        private static const BTN_H:int = 32;
        private static const OPEN_MS:int = 120;
        private static var current:GamepadPanel;

        private var game:MovieClip;
        private var pills:Array = [];
        private var status:TextField;
        private var offBtn:VolumeButton;
        private var defaultsBtn:VolumeButton;
        private var doneBtn:VolumeButton;
        private var bg:MovieClip;
        private var backdrop:Sprite = new Sprite();
        private var pivot:Sprite = new Sprite();
        private var win:Sprite = new Sprite();
        private var m:Boolean = Mobile.active;
        private var pw:int = 534;
        private var ph:int = 0;
        private var rowH:int = 38;
        private var pillH:int = 28;
        private var btnH:int = 32;
        private var topH:int = 28;
        private var wellY:int = 0;
        private var waiting:int = -1;
        private var openAt:int = 0;
        private var noteUntil:int = 0;

        public function GamepadPanel(_arg_1:MovieClip)
        {
            this.game = _arg_1;
            if (this.m)
            {
                this.pillH = Math.max(PILL_H, Mobile.touchPx(8));
                this.topH = this.pillH;
                this.rowH = Math.max(ROW_H, (this.pillH + 8));
                this.btnH = Math.max(BTN_H, Mobile.touchPx(8));
            };
            this.wellY = ((TOP_Y + this.topH) + 26);
            if (this.m)
            {
                this.rowH = Math.min(this.rowH, int(((544 - ((((this.wellY + (WELL_PAD * 2)) + 14) + this.btnH) + 18)) / ROWS)));
                this.pillH = Math.min(this.pillH, (this.rowH - 6));
            };
            this.ph = (((((this.wellY + (WELL_PAD * 2)) + (this.rowH * ROWS)) + 14) + this.btnH) + 18);
            addChild(this.backdrop);
            addChild(this.pivot);
            this.pivot.addChild(this.win);
            this.backdrop.addEventListener(MouseEvent.CLICK, this.onBackdrop, false, 0, true);
            addEventListener(Event.ADDED_TO_STAGE, this.onAdded, false, 0, true);
            addEventListener(Event.REMOVED_FROM_STAGE, this.onRemoved, false, 0, true);
        }

        public static function get isOpen():Boolean
        {
            return ((!(current == null)) && (!(current.stage == null)));
        }

        public static function open(_arg_1:MovieClip):void
        {
            if (((_arg_1 == null) || (_arg_1.stage == null)))
            {
                return;
            };
            if (current != null)
            {
                if (current.parent != null)
                {
                    current.parent.setChildIndex(current, (current.parent.numChildren - 1));
                };
                return;
            };
            current = new GamepadPanel(_arg_1);
            _arg_1.stage.addChild(current);
            current.layout();
        }

        private static function textShadow():DropShadowFilter
        {
            return (new DropShadowFilter(1, 45, 0, 0.6, 2, 2, 1, 1));
        }


        private function onAdded(_arg_1:Event):void
        {
            GamePad.suspended = true;
            stage.addEventListener(KeyboardEvent.KEY_DOWN, this.onKey, true, 200, true);
            stage.addEventListener(KeyboardEvent.KEY_DOWN, this.onKey, false, 200, true);
            stage.addEventListener(Event.RESIZE, this.onResize, false, 0, true);
            addEventListener(Event.ENTER_FRAME, this.onTick, false, 0, true);
        }

        private function onRemoved(_arg_1:Event):void
        {
            GamePad.suspended = KeybindsPanel.isOpen;
            GamePad.cancelCapture();
            removeEventListener(Event.ENTER_FRAME, this.onAnim);
            removeEventListener(Event.ENTER_FRAME, this.onTick);
            if (stage != null)
            {
                stage.removeEventListener(KeyboardEvent.KEY_DOWN, this.onKey, true);
                stage.removeEventListener(KeyboardEvent.KEY_DOWN, this.onKey, false);
                stage.removeEventListener(Event.RESIZE, this.onResize);
            };
            if (current == this)
            {
                current = null;
            };
        }

        private function onResize(_arg_1:Event):void
        {
            this.place();
        }

        private function onKey(_arg_1:KeyboardEvent):void
        {
            if (_arg_1.keyCode != 27)
            {
                return;
            };
            _arg_1.stopImmediatePropagation();
            if (this.waiting >= 0)
            {
                this.stopWaiting();
            }
            else
            {
                this.close();
            };
        }

        private function onBackdrop(_arg_1:MouseEvent):void
        {
            if (this.waiting >= 0)
            {
                this.stopWaiting();
            }
            else
            {
                this.close();
            };
        }

        public function close():void
        {
            if (parent != null)
            {
                parent.removeChild(this);
            };
        }

        private function layout():void
        {
            var _local_9:int;
            var _local_10:int;
            this.buildChrome();
            this.status = MailArt.tf(12, 0xBBBBBB, true);
            this.status.filters = [textShadow()];
            this.win.addChild(this.status);
            var _local_1:TextField = MailArt.tf(13, 15919317, true);
            _local_1.filters = [textShadow()];
            _local_1.text = "Disable Gamepad Input";
            this.offBtn = new VolumeButton(PILL_W, this.topH, "", 13);
            var _local_2:int = int(int(((((this.pw - _local_1.width) - 12) - PILL_W) / 2)));
            _local_1.x = _local_2;
            _local_1.y = (Math.round(((TOP_Y + (this.topH / 2)) - (_local_1.textHeight / 2))) - 2);
            this.offBtn.x = ((_local_2 + int(_local_1.width)) + 12);
            this.offBtn.y = TOP_Y;
            this.offBtn.addEventListener(MouseEvent.CLICK, this.onToggleOff, false, 0, true);
            if (this.m)
            {
                TouchTargets.pad(this.offBtn);
            };
            this.win.addChild(_local_1);
            this.win.addChild(this.offBtn);
            var _local_3:int = ((WELL_PAD * 2) + (this.rowH * ROWS));
            var _local_4:Shape = new Shape();
            _local_4.graphics.beginFill(657930);
            _local_4.graphics.lineStyle(1, 0x2A2A2A, 1, true);
            _local_4.graphics.drawRoundRect(OUT, this.wellY, (this.pw - (OUT * 2)), _local_3, 12, 12);
            _local_4.graphics.endFill();
            _local_4.filters = [new DropShadowFilter(2, 90, 0, 0.5, 4, 4, 1, 1, true)];
            this.win.addChild(_local_4);
            var _local_5:int = int(int(((((this.pw - (OUT * 2)) - (WELL_PAD * 2)) - COL_GAP) / 2)));
            var _local_6:int;
            while (_local_6 < NAMES.length)
            {
                _local_9 = ((_local_6 < ROWS) ? 0 : 1);
                _local_10 = (_local_6 % ROWS);
                this.buildRow(_local_6, ((OUT + WELL_PAD) + (_local_9 * (_local_5 + COL_GAP))), ((this.wellY + WELL_PAD) + (_local_10 * this.rowH)), _local_5);
                _local_6++;
            };
            var _local_7:Shape = new Shape();
            _local_7.graphics.beginFill(MailArt.TRIM, 0.4);
            _local_7.graphics.drawRect(int((this.pw / 2)), ((this.wellY + WELL_PAD) + 4), 1, ((this.rowH * ROWS) - 8));
            _local_7.graphics.endFill();
            this.win.addChild(_local_7);
            var _local_8:int = ((this.wellY + _local_3) + 14);
            this.defaultsBtn = new VolumeButton(BTN_W, this.btnH, "Defaults");
            this.defaultsBtn.x = int((((this.pw / 2) - BTN_W) - 10));
            this.defaultsBtn.y = _local_8;
            this.defaultsBtn.addEventListener(MouseEvent.CLICK, this.onDefaults, false, 0, true);
            this.win.addChild(this.defaultsBtn);
            this.doneBtn = new VolumeButton(BTN_W, this.btnH, "Done");
            this.doneBtn.x = int(((this.pw / 2) + 10));
            this.doneBtn.y = _local_8;
            this.doneBtn.addEventListener(MouseEvent.CLICK, this.onCloseClick, false, 0, true);
            this.win.addChild(this.doneBtn);
            if (this.m)
            {
                TouchTargets.pad(this.defaultsBtn);
                TouchTargets.pad(this.doneBtn);
            };
            this.refresh();
            this.place();
            this.startAnim();
        }

        private function buildRow(_arg_1:int, _arg_2:int, _arg_3:int, _arg_4:int):void
        {
            var _local_6:TextField;
            var _local_7:VolumeButton;
            var _local_5:int = int((_arg_3 + int((this.rowH / 2))));
            _local_6 = MailArt.tf(13, 15919317, true);
            _local_6.filters = [textShadow()];
            _local_6.text = NAMES[_arg_1];
            MailArt.fit(_local_6, ((_arg_4 - PILL_W) - 16));
            _local_6.x = (_arg_2 + 8);
            _local_6.y = (Math.round((_local_5 - (_local_6.textHeight / 2))) - 2);
            this.win.addChild(_local_6);
            _local_7 = new VolumeButton(PILL_W, this.pillH, "", 13);
            _local_7.name = String(_arg_1);
            _local_7.x = (((_arg_2 + _arg_4) - PILL_W) - 6);
            _local_7.y = (_local_5 - (this.pillH / 2));
            _local_7.addEventListener(MouseEvent.CLICK, this.onPill, false, 0, true);
            if (this.m)
            {
                TouchTargets.pad(_local_7);
            };
            this.win.addChild(_local_7);
            this.pills[_arg_1] = _local_7;
        }

        private function onPill(_arg_1:MouseEvent):void
        {
            var _local_2:int = int(_arg_1.currentTarget.name);
            if (this.waiting == _local_2)
            {
                this.stopWaiting();
                return;
            };
            if (GamePad.disabled)
            {
                this.note("Gamepad input is disabled. Turn it back on to change buttons.", 16751226);
                return;
            };
            if (GamePad.connectedName == null)
            {
                this.note("Connect a controller to change its buttons.", 16751226);
                return;
            };
            this.stopWaiting();
            this.waiting = _local_2;
            VolumeButton(this.pills[_local_2]).selected = true;
            VolumeButton(this.pills[_local_2]).label = "Press...";
            this.note((("Press a button on your controller for " + NAMES[_local_2]) + ". Esc to cancel."), MailArt.GOLD);
            GamePad.capture(this.onCaptured);
        }

        private function onCaptured(_arg_1:String):void
        {
            var _local_2:int = this.waiting;
            this.waiting = -1;
            if (_local_2 < 0)
            {
                return;
            };
            GamePad.setBind(_local_2, _arg_1);
            this.noteUntil = 0;
            this.refresh();
        }

        private function stopWaiting():void
        {
            if (this.waiting < 0)
            {
                return;
            };
            GamePad.cancelCapture();
            this.waiting = -1;
            this.noteUntil = 0;
            this.refresh();
        }

        private function onToggleOff(_arg_1:MouseEvent):void
        {
            this.stopWaiting();
            GamePad.setDisabled((!(GamePad.disabled)));
            this.noteUntil = 0;
            this.refresh();
        }

        private function onDefaults(_arg_1:MouseEvent):void
        {
            this.stopWaiting();
            GamePad.resetBinds();
            this.refresh();
        }

        private function note(_arg_1:String, _arg_2:uint):void
        {
            this.status.textColor = _arg_2;
            this.status.text = _arg_1;
            MailArt.fit(this.status, (this.pw - (OUT * 2)));
            this.status.x = int(((this.pw / 2) - (this.status.width / 2)));
            this.status.y = ((this.wellY - this.status.height) - 4);
            this.noteUntil = (getTimer() + 3000);
        }

        private function onTick(_arg_1:Event):void
        {
            if (((this.waiting >= 0) && (GamePad.connectedName == null)))
            {
                this.stopWaiting();
                this.note("Controller disconnected.", 16751226);
                return;
            };
            if ((((this.waiting >= 0) || (this.noteUntil == 0)) || (getTimer() < this.noteUntil)))
            {
                return;
            };
            this.noteUntil = 0;
            this.showStatus();
        }

        private function showStatus():void
        {
            if (this.status == null)
            {
                return;
            };
            var _local_1:String = GamePad.connectedName;
            if (!GameInput.isSupported)
            {
                this.status.textColor = 0x999999;
                this.status.text = "Controllers aren't supported on this device.";
            }
            else
            {
                if (GamePad.disabled)
                {
                    this.status.textColor = 16751226;
                    this.status.text = "Gamepad input is disabled. AQW ignores all controllers.";
                }
                else
                {
                    if (_local_1 == null)
                    {
                        this.status.textColor = 0x999999;
                        this.status.text = "No controller connected. Connect one to change its buttons.";
                    }
                    else
                    {
                        this.status.textColor = 10477690;
                        this.status.text = ("Connected: " + _local_1);
                    };
                };
            };
            MailArt.fit(this.status, (this.pw - (OUT * 2)));
            this.status.x = int(((this.pw / 2) - (this.status.width / 2)));
            this.status.y = ((this.wellY - this.status.height) - 4);
        }

        private function refresh():void
        {
            var _local_3:VolumeButton;
            var _local_1:Boolean = GamePad.disabled;
            this.offBtn.selected = _local_1;
            this.offBtn.label = ((_local_1) ? "On" : "Off");
            var _local_2:int;
            while (_local_2 < this.pills.length)
            {
                _local_3 = this.pills[_local_2];
                _local_3.selected = (_local_2 == this.waiting);
                _local_3.dim = _local_1;
                _local_3.label = ((_local_2 == this.waiting) ? "Press..." : GamePad.label(GamePad.bindOf(_local_2)));
                _local_2++;
            };
            if (((this.waiting < 0) && (this.noteUntil == 0)))
            {
                this.showStatus();
            };
        }

        private function buildChrome():void
        {
            var cls:Class;
            try
            {
                cls = (getDefinitionByName("LPFPanelBg") as Class);
            }
            catch(e:Error)
            {
                cls = null;
            };
            if (cls != null)
            {
                try
                {
                    this.bg = (new (cls)() as MovieClip);
                }
                catch(e2:Error)
                {
                    bg = null;
                };
            };
            if (this.bg == null)
            {
                this.buildFallbackChrome();
                return;
            };
            this.win.addChildAt(this.bg, 0);
            try
            {
                this.bg.frame.width = this.pw;
                this.bg.frame.height = this.ph;
                this.bg.bg.width = (this.pw - 12);
                this.bg.bg.height = (this.ph - 10);
                this.bg.btnClose.x = (this.pw - 31);
            }
            catch(e3:Error)
            {
            };
            try
            {
                if (("dragonLeft" in this.bg))
                {
                    this.bg.dragonLeft.visible = false;
                };
            }
            catch(e4:Error)
            {
            };
            try
            {
                if (("dragonRight" in this.bg))
                {
                    this.bg.dragonRight.visible = false;
                };
            }
            catch(e5:Error)
            {
            };
            try
            {
                this.bg.tTitle.text = "Gamepad Controls";
                this.bg.tTitle.textColor = 0xFFFFFF;
                this.bg.tTitle.x = int(((this.pw / 2) - (this.bg.tTitle.width / 2)));
            }
            catch(e6:Error)
            {
            };
            try
            {
                this.bg.btnClose.addEventListener(MouseEvent.CLICK, this.onCloseClick, false, 0, true);
                if (this.m)
                {
                    TouchTargets.pad((this.bg.btnClose as InteractiveObject));
                };
            }
            catch(e7:Error)
            {
            };
        }

        private function buildFallbackChrome():void
        {
            var _local_1:Shape = new Shape();
            var _local_2:Graphics = _local_1.graphics;
            var _local_3:Matrix = new Matrix();
            _local_3.createGradientBox(this.pw, this.ph, (Math.PI / 2), 0, 0);
            _local_2.lineStyle(2, MailArt.TRIM, 1, true);
            _local_2.beginGradientFill(GradientType.LINEAR, [0x222222, 0x141414], [1, 1], [0, 0xFF], _local_3);
            _local_2.drawRoundRect(0, 0, this.pw, this.ph, 12, 12);
            _local_2.endFill();
            this.win.addChildAt(_local_1, 0);
            var _local_4:TextField = MailArt.tf(14, 0xFFFFFF, true);
            _local_4.filters = [textShadow()];
            _local_4.text = "Gamepad Controls";
            _local_4.x = int(((this.pw / 2) - (_local_4.width / 2)));
            _local_4.y = 10;
            this.win.addChild(_local_4);
        }

        private function place():void
        {
            if (stage == null)
            {
                return;
            };
            var _local_1:Number = stage.stageWidth;
            var _local_2:Number = stage.stageHeight;
            this.backdrop.graphics.clear();
            this.backdrop.graphics.beginFill(0, 0.4);
            this.backdrop.graphics.drawRect(0, 0, _local_1, _local_2);
            this.backdrop.graphics.endFill();
            var _local_3:int = int(Math.round(((_local_1 - this.pw) / 2)));
            var _local_4:int = int(Math.round(((_local_2 - this.ph) / 2)));
            if ((((_local_4 + this.ph) > 500) && (this.ph <= 500)))
            {
                _local_4 = (500 - this.ph);
            };
            this.win.x = (-(this.pw) / 2);
            this.win.y = (-(this.ph) / 2);
            this.pivot.x = (_local_3 + (this.pw / 2));
            this.pivot.y = (_local_4 + (this.ph / 2));
        }

        private function startAnim():void
        {
            this.openAt = getTimer();
            alpha = 0;
            this.pivot.scaleX = (this.pivot.scaleY = 0.96);
            addEventListener(Event.ENTER_FRAME, this.onAnim, false, 0, true);
        }

        private function onAnim(_arg_1:Event):void
        {
            var _local_2:Number = Math.min(1, ((getTimer() - this.openAt) / OPEN_MS));
            var _local_3:Number = (1 - ((1 - _local_2) * (1 - _local_2)));
            alpha = _local_3;
            this.pivot.scaleX = (this.pivot.scaleY = (0.96 + (0.04 * _local_3)));
            if (_local_2 < 1)
            {
                return;
            };
            alpha = 1;
            this.pivot.scaleX = (this.pivot.scaleY = 1);
            removeEventListener(Event.ENTER_FRAME, this.onAnim);
        }

        private function onCloseClick(_arg_1:MouseEvent):void
        {
            this.close();
        }


    }
}//package liteAssets.mobile

