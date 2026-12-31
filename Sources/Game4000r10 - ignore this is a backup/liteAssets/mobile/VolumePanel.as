// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.mobile.VolumePanel

package liteAssets.mobile
{
    import flash.display.Sprite;
    import flash.display.MovieClip;
    import flash.display.DisplayObject;
    import flash.geom.Rectangle;
    import flash.display.InteractiveObject;
    import flash.display.SimpleButton;
    import flash.display.DisplayObjectContainer;
    import flash.filters.DropShadowFilter;
    import flash.events.Event;
    import flash.events.KeyboardEvent;
    import flash.events.MouseEvent;
    import flash.display.Shape;
    import flash.text.TextField;
    import flash.display.Graphics;
    import flash.geom.Matrix;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import flash.text.*;
    import liteAssets.draw.*;
    import flash.media.*;
    import flash.utils.*;
    import flash.filters.*;

    public class VolumePanel extends Sprite 
    {

        private static const KEYS:Object = {
            "all":"iSoundAll",
            "music":"iSoundMusic",
            "fx":"iSoundFX"
        };
        private static const DEFAULTS:Object = {
            "all":1,
            "music":0.35,
            "fx":1
        };
        private static const MUTES:Object = {
            "all":"bMuteAll",
            "music":"bMuteMusic",
            "fx":"bMuteFX"
        };
        private static const CHANNELS:Array = ["all", "music", "fx"];
        private static const LABELS:Object = {
            "all":"Master",
            "music":"Music",
            "fx":"Sound FX"
        };
        private static const SUBS:Object = {
            "all":"All game audio",
            "music":"Background music",
            "fx":"Effects & combat sounds"
        };
        private static const ROW_H:Object = {
            "all":72,
            "music":58,
            "fx":58
        };
        private static const W:int = 534;
        private static const H:int = 318;
        private static const FOOT_IN:int = 40;
        private static const OUT:int = 16;
        private static const INSET:int = 16;
        private static const GAP:int = 12;
        private static const WELL_Y:int = 46;
        private static const WELL_PAD:int = 6;
        private static const ICON:int = 40;
        private static const LABEL_W:int = 132;
        private static const PILL_W:int = 52;
        private static const PILL_H:int = 24;
        private static const BTN_W:int = 112;
        private static const BTN_H:int = 32;
        private static const OPEN_MS:int = 120;
        private static const SOUND_BTN:String = "btnSoundSettings";
        private static var current:VolumePanel;

        private var game:MovieClip;
        private var sliders:Object = {};
        private var pills:Object = {};
        private var icons:Object = {};
        private var muteAllBtn:VolumeButton;
        private var defaultsBtn:VolumeButton;
        private var doneBtn:VolumeButton;
        private var bg:MovieClip;
        private var fallbackClose:Sprite;
        private var backdrop:Sprite = new Sprite();
        private var pivot:Sprite = new Sprite();
        private var win:Sprite = new Sprite();
        private var m:Boolean = Mobile.active;
        private var pw:int = 534;
        private var ph:int = 318;
        private var icon:int = 40;
        private var btnH:int = 32;
        private var rowH:Object = ROW_H;
        private var lastDragEnd:int = -1000;
        private var openAt:int = 0;

        public function VolumePanel(_arg_1:MovieClip)
        {
            var _local_2:int;
            super();
            this.game = _arg_1;
            if (this.m)
            {
                _local_2 = Mobile.touchPx(9);
                this.icon = Mobile.touchPx(8);
                this.btnH = Mobile.touchPx(8);
                this.rowH = {
                    "all":Math.max(ROW_H.all, _local_2),
                    "music":Math.max(ROW_H.music, _local_2),
                    "fx":Math.max(ROW_H.fx, _local_2)
                };
                this.pw = ((W + this.icon) - ICON);
                this.ph = ((((H + (this.rowH.all - ROW_H.all)) + (this.rowH.music - ROW_H.music)) + (this.rowH.fx - ROW_H.fx)) + (this.btnH - BTN_H));
            };
            addChild(this.backdrop);
            addChild(this.pivot);
            this.pivot.addChild(this.win);
            this.backdrop.addEventListener(MouseEvent.CLICK, this.onBackdrop, false, 0, true);
            addEventListener(Event.ADDED_TO_STAGE, this.onAdded, false, 0, true);
            addEventListener(Event.REMOVED_FROM_STAGE, this.onRemoved, false, 0, true);
        }

        public static function effective(_arg_1:String):Number
        {
            var _local_2:Object = prefs(Mobile.game);
            if (_local_2 == null)
            {
                return (DEFAULTS[_arg_1]);
            };
            if (_local_2["bMuteAll"] == true)
            {
                return (0);
            };
            if (((!(_arg_1 == "all")) && (_local_2[MUTES[_arg_1]] == true)))
            {
                return (0);
            };
            var _local_3:* = _local_2[KEYS[_arg_1]];
            var _local_4:Number = ((_local_3 != null) ? Number(_local_3) : DEFAULTS[_arg_1]);
            return ((isNaN(_local_4)) ? DEFAULTS[_arg_1] : _local_4);
        }

        public static function applyAll(_arg_1:MovieClip):void
        {
            if (_arg_1 == null)
            {
                return;
            };
            SoundMixer.soundTransform = new SoundTransform(effective("all"));
            if (_arg_1.mixer != null)
            {
                _arg_1.mixer.stf = new SoundTransform(effective("fx"));
            };
            if ((((!(_arg_1.world == null)) && (!(_arg_1.world.sController == null))) && (!(_arg_1.world.sController.mChannel == null))))
            {
                _arg_1.world.sController.mChannel.soundTransform = new SoundTransform(effective("music"));
            };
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
            current = new VolumePanel(_arg_1);
            _arg_1.stage.addChild(current);
            current.layout();
        }

        public static function soundButton(_arg_1:DisplayObjectContainer, _arg_2:Function):void
        {
            var _local_15:DisplayObject;
            var _local_16:Rectangle;
            var _local_17:DisplayObject;
            var _local_18:Rectangle;
            var _local_19:Number;
            var _local_20:Number;
            var _local_21:int;
            var _local_22:InteractiveObject;
            if (_arg_1 == null)
            {
                return;
            };
            var _local_3:DisplayObject = _arg_1.getChildByName(SOUND_BTN);
            if (_local_3 != null)
            {
                _arg_1.removeChild(_local_3);
            };
            var _local_4:SimpleButton = (_arg_1.getChildByName("btnMusic") as SimpleButton);
            var _local_5:Array = [_local_4, _arg_1.getChildByName("btnFX"), _arg_1.getChildByName("btnAllSound")];
            if (((_local_4 == null) || (_local_5[2] == null)))
            {
                return;
            };
            VolumeButton.captureNative(_local_4);
            var _local_6:Rectangle = _local_4.getBounds(_arg_1);
            var _local_7:Rectangle = _local_6.clone();
            var _local_8:Array = [];
            var _local_9:int;
            var _local_10:int;
            while (_local_10 < _local_5.length)
            {
                _local_15 = (_local_5[_local_10] as DisplayObject);
                if (_local_15 != null)
                {
                    _local_16 = _local_15.getBounds(_arg_1);
                    _local_8.push(_local_16);
                    _local_7 = _local_7.union(_local_16);
                    _local_9 = Math.max(_local_9, _arg_1.getChildIndex(_local_15));
                    _local_15.visible = false;
                };
                _local_10++;
            };
            var _local_11:int;
            while (_local_11 < _arg_1.numChildren)
            {
                _local_17 = _arg_1.getChildAt(_local_11);
                if (!((!(_local_17 is StaticText)) && (!(_local_17 is TextField))))
                {
                    _local_18 = _local_17.getBounds(_arg_1);
                    _local_19 = (_local_18.x + (_local_18.width / 2));
                    _local_20 = (_local_18.y + (_local_18.height / 2));
                    _local_21 = 0;
                    while (_local_21 < _local_8.length)
                    {
                        if (Rectangle(_local_8[_local_21]).contains(_local_19, _local_20))
                        {
                            _local_17.visible = false;
                            _local_9 = Math.max(_local_9, _local_11);
                            break;
                        };
                        _local_21++;
                    };
                };
                _local_11++;
            };
            var _local_12:VolumeButton = new VolumeButton(Math.round((_local_7.right - _local_7.x)), Math.round(_local_6.height), "Sound Settings", 12);
            _local_12.name = SOUND_BTN;
            _local_12.x = Math.round(_local_7.x);
            _local_12.y = Math.round(_local_6.y);
            _local_12.addEventListener(MouseEvent.CLICK, _arg_2, false, 0, true);
            _arg_1.addChildAt(_local_12, (_local_9 + 1));
            if (!Mobile.active)
            {
                return;
            };
            var _local_13:Array = [];
            var _local_14:int;
            while (_local_14 < _arg_1.numChildren)
            {
                _local_22 = (_arg_1.getChildAt(_local_14) as InteractiveObject);
                if (((!(_local_22 == null)) && (!(_local_22 == _local_12))))
                {
                    _local_13.push(_local_22);
                };
                _local_14++;
            };
            TouchTargets.pad(_local_12, 0, 0, QtyTouch.band(_local_12, null, _local_13));
        }

        public static function touchLabel():String
        {
            var _local_1:String = Mobile.mode;
            return ("Mobile Controls: " + ((_local_1 == "on") ? "On" : ((_local_1 == "off") ? "Off" : "Auto")));
        }

        public static function cycleTouch():String
        {
            var _local_1:String = Mobile.mode;
            Mobile.setMode(((_local_1 == "auto") ? "on" : ((_local_1 == "on") ? "off" : "auto")));
            return (touchLabel());
        }

        private static function prefs(_arg_1:MovieClip):Object
        {
            if (((_arg_1 == null) || (_arg_1.litePreference == null)))
            {
                return (null);
            };
            if (_arg_1.litePreference.data.dOptions == null)
            {
                _arg_1.litePreference.data.dOptions = {};
            };
            return (_arg_1.litePreference.data.dOptions);
        }

        private static function level(_arg_1:Object, _arg_2:String):Number
        {
            var _local_3:* = _arg_1[KEYS[_arg_2]];
            var _local_4:Number = ((_local_3 != null) ? Number(_local_3) : DEFAULTS[_arg_2]);
            if (isNaN(_local_4))
            {
                _local_4 = DEFAULTS[_arg_2];
            };
            return (Math.round((_local_4 * 100)));
        }

        private static function isMuted(_arg_1:Object, _arg_2:String):Boolean
        {
            var _local_3:* = (_arg_1["bMuteAll"] == true);
            return ((_arg_2 == "all") ? _local_3 : ((_local_3) || (_arg_1[MUTES[_arg_2]] == true)));
        }

        private static function textShadow():DropShadowFilter
        {
            return (new DropShadowFilter(1, 45, 0, 0.6, 2, 2, 1, 1));
        }


        private function onAdded(_arg_1:Event):void
        {
            stage.addEventListener(KeyboardEvent.KEY_DOWN, this.onKey, false, 0, true);
            stage.addEventListener(Event.RESIZE, this.onResize, false, 0, true);
        }

        private function onRemoved(_arg_1:Event):void
        {
            removeEventListener(Event.ENTER_FRAME, this.onAnim);
            if (stage != null)
            {
                stage.removeEventListener(KeyboardEvent.KEY_DOWN, this.onKey);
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
            if (_arg_1.keyCode == 27)
            {
                this.close();
            };
        }

        private function onBackdrop(_arg_1:MouseEvent):void
        {
            if ((getTimer() - this.lastDragEnd) < 400)
            {
                return;
            };
            this.close();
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
            var _local_6:String;
            var _local_7:Shape;
            this.buildChrome();
            var _local_1:int = (((((WELL_PAD * 2) + this.rowH.all) + 1) + this.rowH.music) + this.rowH.fx);
            var _local_2:Shape = new Shape();
            _local_2.graphics.beginFill(657930);
            _local_2.graphics.lineStyle(1, 0x2A2A2A, 1, true);
            _local_2.graphics.drawRoundRect(OUT, WELL_Y, (this.pw - (OUT * 2)), _local_1, 12, 12);
            _local_2.graphics.endFill();
            _local_2.filters = [new DropShadowFilter(2, 90, 0, 0.5, 4, 4, 1, 1, true)];
            this.win.addChild(_local_2);
            var _local_3:int = (WELL_Y + WELL_PAD);
            var _local_4:int;
            while (_local_4 < CHANNELS.length)
            {
                _local_6 = CHANNELS[_local_4];
                this.buildRow(_local_6, _local_3, this.rowH[_local_6]);
                _local_3 = (_local_3 + this.rowH[_local_6]);
                if (_local_6 == "all")
                {
                    _local_7 = new Shape();
                    _local_7.graphics.beginFill(MailArt.TRIM, 0.4);
                    _local_7.graphics.drawRect((OUT + INSET), _local_3, (this.pw - ((OUT + INSET) * 2)), 1);
                    _local_7.graphics.endFill();
                    this.win.addChild(_local_7);
                    _local_3 = (_local_3 + 1);
                };
                _local_4++;
            };
            var _local_5:int = ((WELL_Y + _local_1) + 14);
            this.muteAllBtn = new VolumeButton(BTN_W, this.btnH, "Mute All");
            this.muteAllBtn.x = FOOT_IN;
            this.muteAllBtn.y = _local_5;
            this.muteAllBtn.addEventListener(MouseEvent.CLICK, this.onMuteAll, false, 0, true);
            this.win.addChild(this.muteAllBtn);
            this.defaultsBtn = new VolumeButton(BTN_W, this.btnH, "Defaults");
            this.defaultsBtn.x = ((this.pw - BTN_W) / 2);
            this.defaultsBtn.y = _local_5;
            this.defaultsBtn.addEventListener(MouseEvent.CLICK, this.onDefaults, false, 0, true);
            this.win.addChild(this.defaultsBtn);
            this.doneBtn = new VolumeButton(BTN_W, this.btnH, "Done");
            this.doneBtn.x = ((this.pw - FOOT_IN) - BTN_W);
            this.doneBtn.y = _local_5;
            this.doneBtn.addEventListener(MouseEvent.CLICK, this.onCloseClick, false, 0, true);
            this.win.addChild(this.doneBtn);
            if (this.m)
            {
                TouchTargets.pad(this.muteAllBtn);
                TouchTargets.pad(this.defaultsBtn);
                TouchTargets.pad(this.doneBtn);
            };
            this.refresh();
            this.place();
            this.startAnim();
        }

        private function buildRow(_arg_1:String, _arg_2:int, _arg_3:int):void
        {
            var _local_4:int = int((_arg_2 + int((_arg_3 / 2))));
            var _local_5:int = (OUT + INSET);
            var _local_6:int = ((_local_5 + this.icon) + GAP);
            var _local_7:VolumeButton = new VolumeButton(this.icon, this.icon);
            _local_7.name = _arg_1;
            _local_7.x = _local_5;
            _local_7.y = (_local_4 - (this.icon / 2));
            _local_7.addEventListener(MouseEvent.CLICK, this.onMute, false, 0, true);
            if (this.m)
            {
                TouchTargets.pad(_local_7);
            };
            this.win.addChild(_local_7);
            this.icons[_arg_1] = _local_7;
            var _local_8:* = (_arg_1 == "all");
            var _local_9:TextField = MailArt.tf(((_local_8) ? 15 : 13), ((_local_8) ? 0xFFFFFF : 15919317), true);
            _local_9.filters = [textShadow()];
            _local_9.text = LABELS[_arg_1];
            MailArt.fit(_local_9, (LABEL_W - 4));
            var _local_10:TextField = MailArt.tf(11, 0x999999);
            _local_10.filters = [textShadow()];
            _local_10.text = SUBS[_arg_1];
            MailArt.fit(_local_10, (LABEL_W - 4));
            var _local_11:Number = ((_local_9.textHeight + 1) + _local_10.textHeight);
            _local_9.x = (_local_6 - 2);
            _local_9.y = (Math.round((_local_4 - (_local_11 / 2))) - 2);
            _local_10.x = (_local_6 - 2);
            _local_10.y = ((_local_9.y + Math.round(_local_9.textHeight)) + 1);
            this.win.addChild(_local_9);
            this.win.addChild(_local_10);
            var _local_12:TouchSlider = new TouchSlider();
            _local_12.name = _arg_1;
            _local_12.x = (((_local_6 + LABEL_W) + GAP) + (TouchSlider.THUMB / 2));
            _local_12.y = _local_4;
            _local_12.addEventListener(Event.CHANGE, this.onSlide, false, 0, true);
            _local_12.addEventListener(Event.COMPLETE, this.onSlideDone, false, 0, true);
            this.win.addChild(_local_12);
            this.sliders[_arg_1] = _local_12;
            var _local_13:Sprite = new Sprite();
            _local_13.mouseEnabled = false;
            _local_13.mouseChildren = false;
            _local_13.graphics.lineStyle(1, 0x3A3A3A, 1, true);
            _local_13.graphics.beginFill(0x1A1A1A);
            _local_13.graphics.drawRoundRect(0, 0, PILL_W, PILL_H, PILL_H, PILL_H);
            _local_13.graphics.endFill();
            var _local_14:TextField = MailArt.tf(13, MailArt.GOLD, true);
            _local_14.filters = [textShadow()];
            _local_13.addChild(_local_14);
            _local_13.x = (((_local_12.x + TouchSlider.TRACK_W) + (TouchSlider.THUMB / 2)) + GAP);
            _local_13.y = (_local_4 - (PILL_H / 2));
            this.win.addChild(_local_13);
            this.pills[_arg_1] = _local_14;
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
                this.bg.tTitle.text = "Sound Settings";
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
            _local_4.text = "Sound Settings";
            _local_4.x = int(((this.pw / 2) - (_local_4.width / 2)));
            _local_4.y = 10;
            this.win.addChild(_local_4);
            this.fallbackClose = new Sprite();
            var _local_5:Graphics = this.fallbackClose.graphics;
            _local_5.beginFill(3807770);
            _local_5.lineStyle(1, 9054762, 1, true);
            _local_5.drawRoundRect(0, 0, 22, 22, 6, 6);
            _local_5.endFill();
            var _local_6:TextField = MailArt.tf(12, 16748688, true);
            _local_6.text = "X";
            _local_6.x = Math.round(((22 - _local_6.width) / 2));
            _local_6.y = Math.round(((22 - _local_6.height) / 2));
            this.fallbackClose.addChild(_local_6);
            this.fallbackClose.x = (this.pw - 31);
            this.fallbackClose.y = 8;
            this.fallbackClose.buttonMode = true;
            this.fallbackClose.mouseChildren = false;
            this.fallbackClose.addEventListener(MouseEvent.CLICK, this.onCloseClick, false, 0, true);
            if (this.m)
            {
                TouchTargets.pad(this.fallbackClose);
            };
            this.win.addChild(this.fallbackClose);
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

        private function setPill(_arg_1:String, _arg_2:Number):void
        {
            var _local_3:TextField = this.pills[_arg_1];
            _local_3.text = (_arg_2 + "%");
            _local_3.x = Math.round(((PILL_W - _local_3.width) / 2));
            _local_3.y = Math.round(((PILL_H - _local_3.height) / 2));
        }

        private function onSlide(_arg_1:Event):void
        {
            var _local_2:TouchSlider = TouchSlider(_arg_1.currentTarget);
            var _local_3:Object = prefs(this.game);
            if (_local_3 == null)
            {
                return;
            };
            _local_3[KEYS[_local_2.name]] = (_local_2.value / 100);
            this.setPill(_local_2.name, _local_2.value);
            VolumeButton(this.icons[_local_2.name]).speaker(_local_2.value, isMuted(_local_3, _local_2.name));
            applyAll(this.game);
        }

        private function onSlideDone(_arg_1:Event):void
        {
            this.lastDragEnd = getTimer();
            this.flush();
            if (DisplayObject(_arg_1.currentTarget).name == "fx")
            {
                try
                {
                    if (this.game.mixer != null)
                    {
                        this.game.mixer.playSound("Click");
                    };
                }
                catch(err:Error)
                {
                };
            };
        }

        private function onMute(_arg_1:MouseEvent):void
        {
            var _local_2:Object = prefs(this.game);
            if (_local_2 == null)
            {
                return;
            };
            var _local_3:String = MUTES[DisplayObject(_arg_1.currentTarget).name];
            _local_2[_local_3] = (!(_local_2[_local_3] == true));
            this.finish();
        }

        private function onMuteAll(_arg_1:MouseEvent):void
        {
            var _local_2:Object = prefs(this.game);
            if (_local_2 == null)
            {
                return;
            };
            _local_2["bMuteAll"] = (!(_local_2["bMuteAll"] == true));
            this.finish();
        }

        private function onDefaults(_arg_1:MouseEvent):void
        {
            var _local_4:String;
            var _local_2:Object = prefs(this.game);
            if (_local_2 == null)
            {
                return;
            };
            var _local_3:int;
            while (_local_3 < CHANNELS.length)
            {
                _local_4 = CHANNELS[_local_3];
                _local_2[KEYS[_local_4]] = DEFAULTS[_local_4];
                _local_2[MUTES[_local_4]] = false;
                _local_3++;
            };
            this.finish();
        }

        private function finish():void
        {
            applyAll(this.game);
            this.flush();
            this.refresh();
        }

        private function flush():void
        {
            try
            {
                if (this.game.litePreference != null)
                {
                    this.game.litePreference.flush();
                };
            }
            catch(e:Error)
            {
            };
        }

        private function refresh():void
        {
            var _local_4:String;
            var _local_5:Number;
            var _local_6:Boolean;
            var _local_7:TouchSlider;
            var _local_1:Object = prefs(this.game);
            if (_local_1 == null)
            {
                return;
            };
            var _local_2:int;
            while (_local_2 < CHANNELS.length)
            {
                _local_4 = CHANNELS[_local_2];
                _local_5 = level(_local_1, _local_4);
                _local_6 = isMuted(_local_1, _local_4);
                _local_7 = this.sliders[_local_4];
                _local_7.value = _local_5;
                _local_7.alpha = ((_local_6) ? 0.5 : 1);
                this.setPill(_local_4, _local_5);
                VolumeButton(this.icons[_local_4]).speaker(_local_5, _local_6);
                _local_2++;
            };
            var _local_3:* = (_local_1["bMuteAll"] == true);
            this.muteAllBtn.selected = _local_3;
            this.muteAllBtn.label = ((_local_3) ? "Unmute All" : "Mute All");
        }


    }
}//package liteAssets.mobile

