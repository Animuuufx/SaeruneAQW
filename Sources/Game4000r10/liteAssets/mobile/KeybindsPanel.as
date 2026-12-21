// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.mobile.KeybindsPanel

package liteAssets.mobile
{
    import flash.display.Sprite;
    import flash.display.MovieClip;
    import flash.display.Shape;
    import flash.text.TextField;
    import flash.filters.DropShadowFilter;
    import flash.events.Event;
    import flash.events.MouseEvent;
    import liteAssets.listOptionsItem.RowHeader;
    import flash.display.DisplayObject;
    import flash.events.KeyboardEvent;
    import flash.geom.Matrix;
    import flash.display.Graphics;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import flash.text.*;
    import flash.ui.*;
    import liteAssets.draw.*;
    import flash.utils.*;
    import flash.filters.*;
    import liteAssets.listOptionsItem.*;

    public class KeybindsPanel extends Sprite 
    {

        public static const SECTIONS:Array = [["Combat", ["Auto Attack", "Skill 1", "Skill 2", "Skill 3", "Skill 4", "Skill 5", "Target Random Monster", "Cancel Target", "Rest", "Dash", "Jump"]], ["Movement", ["Move Up", "Move Left", "Move Down", "Move Right"]], ["Interface", ["Inventory", "Bank", "Quest Log", "Character Panel", "Outfits", "Friends List", "Friendships UI", "Area List", "Options", "Stats Overview", "Player HP Bar", "Hide UI", "Battle Analyzer", "Battle Analyzer Toggle"]], ["Drops", ["Custom Drops UI", "Decline All Drops"]], ["World & Camera", ["Camera Tool", "World Camera", "World Camera's Hide", "Travel Menu's Travel", "Hide Monsters", "Hide Players"]], ["Developer", ["@ Debugger - Cell Menu", "@ Debugger - Packet Logger"]]];
        public static const DESC:Object = {
            "Camera Tool":"Launches Camera Tool",
            "World Camera":"Launches World Camera",
            "Target Random Monster":"Targets a random monster in your room if available",
            "Inventory":"Opens your inventory",
            "Bank":"Opens the bank if you have a bank pet or bank cape in your inventory",
            "Quest Log":"Opens your quest log where you can turn in your completed quests",
            "Friends List":"Opens your friends list",
            "Character Panel":"Opens the character panel",
            "Player HP Bar":"Toggles the appearance of an HP bar above all player heads",
            "Options":"Opens the options",
            "Area List":"Opens up the /who list that shows who's in the map",
            "Jump":"Makes your player do the jump animation",
            "Auto Attack":"Activates the attack that every class knows",
            "Skill 1":"Activates the first skill of your class if available",
            "Skill 2":"Activates the second skill of your class if available",
            "Skill 3":"Activates the third skill of your class if available",
            "Skill 4":"Activates the fourth skill of your class if available",
            "Skill 5":"Activates the potion slot if available",
            "Travel Menu's Travel":"The keybind used to travel to the next map in the list for the Travel Menu",
            "World Camera's Hide":"The keybind used to hide the World Camera's ui",
            "Rest":"Your character will start resting to restore HP / MP",
            "Hide Monsters":"Toggles the hide monsters function located on your player portrait",
            "Hide Players":"Toggles the hide players feature",
            "Cancel Target":"Cancels your target if available. Cooldown is your auto attack speed. (Has a minimum cooldown of 2 seconds)",
            "Hide UI":"Hides portraits and map information located on the bottom right",
            "Battle Analyzer":"Launches Battle Analyzer",
            "Decline All Drops":"Declines all the drops on your screen. Be very cautious when binding this to a key",
            "Stats Overview":"Toggle the Stats Panel/Overview!",
            "Battle Analyzer Toggle":"Toggles the Start/Stop of Battle Analyzer",
            "Custom Drops UI":"Toggles the visibility of Custom Drops UI",
            "@ Debugger - Cell Menu":"Toggles the visibility of the Cell Menu",
            "@ Debugger - Packet Logger":"Toggles the visibility of the Packet Logger",
            "Dash":"After activating this keybind, your next movement click will be a dash.",
            "Move Up":"Walks your player up",
            "Move Left":"Walks your player left",
            "Move Down":"Walks your player down",
            "Move Right":"Walks your player right",
            "Outfits":"Opens the Outfits interface",
            "Friendships UI":"Opens the Friendships UI interface"
        };
        private static const NAMES:Object = {
            "BACKQUOTE":"`",
            "MINUS":"-",
            "EQUAL":"=",
            "LEFTBRACKET":"[",
            "RIGHTBRACKET":"]",
            "BACKSLASH":"\\",
            "SEMICOLON":";",
            "QUOTE":"'",
            "COMMA":",",
            "PERIOD":".",
            "SLASH":"/",
            "SPACE":"Space",
            "TAB":"Tab",
            "ESCAPE":"Esc",
            "SHIFT":"Shift",
            "CONTROL":"Ctrl",
            "ALTERNATE":"Alt",
            "CAPS_LOCK":"Caps Lock",
            "BACKSPACE":"Backspace",
            "DELETE":"Delete",
            "INSERT":"Insert",
            "HOME":"Home",
            "END":"End",
            "PAGE_UP":"Page Up",
            "PAGE_DOWN":"Page Down",
            "UP":"Up",
            "DOWN":"Down",
            "LEFT":"Left",
            "RIGHT":"Right",
            "ENTER":"Enter",
            "NUMPAD_ENTER":"Enter",
            "NUMPAD_ADD":"Num +",
            "NUMPAD_SUBTRACT":"Num -",
            "NUMPAD_MULTIPLY":"Num *",
            "NUMPAD_DIVIDE":"Num /",
            "NUMPAD_DECIMAL":"Num .",
            "COMMAND":"Cmd"
        };
        protected static const W:int = 640;
        protected static const H:int = 440;
        protected static const OUT:int = 16;
        protected static const SEARCH_Y:int = 42;
        protected static const SEARCH_H:int = 26;
        protected static const WELL_Y:int = 76;
        protected static const PAD:int = 10;
        protected static const COL_GAP:int = 22;
        protected static const ROW_H:int = 34;
        protected static const PILL_W:int = 104;
        protected static const PILL_H:int = 24;
        protected static const BAR_W:int = 8;
        protected static const BTN_W:int = 112;
        protected static const BTN_H:int = 32;
        private static const OPEN_MS:int = 120;
        private static const WHEEL_ROW:Number = 34;
        private static var current:KeybindsPanel;
        private static var keyNames:Object;
        private static const IDLE_NOTE:String = "Click a key to change it. Backspace clears it.";

        protected var game:MovieClip;
        private var bg:MovieClip;
        private var backdrop:Sprite = new Sprite();
        private var pivot:Sprite = new Sprite();
        protected var win:Sprite = new Sprite();
        protected var content:Sprite = new Sprite();
        private var viewMask:Shape = new Shape();
        private var track:Sprite = new Sprite();
        private var thumb:Sprite = new Sprite();
        protected var search:TextField;
        private var placeholder:TextField;
        protected var note:TextField;
        protected var resetBtn:VolumeButton;
        private var doneBtn:VolumeButton;
        private var scroller:TouchScroll;
        private var pills:Object = {};
        protected var m:Boolean = Mobile.active;
        protected var rowH:int = 34;
        protected var pillH:int = 24;
        protected var btnH:int = 32;
        private var wellH:int;
        private var viewH:int;
        private var pos:Number = 0;
        private var contentH:Number = 0;
        private var waiting:String = null;
        private var swallowUp:int = -1;
        private var dragOff:Number = -1;
        private var openAt:int = 0;
        private var cancelledByDown:Boolean = false;

        public function KeybindsPanel(_arg_1:MovieClip)
        {
            this.game = _arg_1;
            if (this.m)
            {
                this.pillH = Math.max(PILL_H, Mobile.touchPx(7));
                this.rowH = Math.max(ROW_H, (this.pillH + 10));
                this.btnH = Math.max(BTN_H, Mobile.touchPx(8));
            };
            this.wellH = (((H - WELL_Y) - this.btnH) - 30);
            this.viewH = (this.wellH - 2);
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
            current = new KeybindsPanel(_arg_1);
            _arg_1.stage.addChild(current);
            current.layout();
        }

        public static function keyLabel(_arg_1:uint):String
        {
            var _local_5:String;
            if (((_arg_1 >= 48) && (_arg_1 <= 57)))
            {
                return (String((_arg_1 - 48)));
            };
            if (((_arg_1 >= 65) && (_arg_1 <= 90)))
            {
                return (String.fromCharCode(_arg_1));
            };
            if (((_arg_1 >= 96) && (_arg_1 <= 105)))
            {
                return ("Num " + (_arg_1 - 96));
            };
            if (((_arg_1 >= 112) && (_arg_1 <= 126)))
            {
                return ("F" + (_arg_1 - 111));
            };
            if (keyNames == null)
            {
                keyNames = {};
                for each (_local_5 in describeType(Keyboard).constant.@name)
                {
                    keyNames[Keyboard[_local_5]] = _local_5;
                };
            };
            var _local_2:String = keyNames[_arg_1];
            if (_local_2 == null)
            {
                return ("Key " + _arg_1);
            };
            if (NAMES[_local_2] != null)
            {
                return (NAMES[_local_2]);
            };
            var _local_3:Array = _local_2.toLowerCase().split("_");
            var _local_4:int;
            while (_local_4 < _local_3.length)
            {
                _local_3[_local_4] = (String(_local_3[_local_4]).charAt(0).toUpperCase() + String(_local_3[_local_4]).substr(1));
                _local_4++;
            };
            return (_local_3.join(" "));
        }

        protected static function textShadow():DropShadowFilter
        {
            return (new DropShadowFilter(1, 45, 0, 0.6, 2, 2, 1, 1));
        }


        private function onAdded(_arg_1:Event):void
        {
            stage.addEventListener(KeyboardEvent.KEY_DOWN, this.onKeyDown, true, 200, true);
            stage.addEventListener(KeyboardEvent.KEY_DOWN, this.onKeyDown, false, 200, true);
            stage.addEventListener(KeyboardEvent.KEY_UP, this.onKeyUp, true, 200, true);
            stage.addEventListener(KeyboardEvent.KEY_UP, this.onKeyUp, false, 200, true);
            stage.addEventListener(MouseEvent.MOUSE_DOWN, this.onStageDown, true, 0, true);
            stage.addEventListener(MouseEvent.MOUSE_WHEEL, this.onWheel, true, 0, true);
            GamePad.suspended = true;
            stage.addEventListener(Event.RESIZE, this.onResize, false, 0, true);
        }

        private function onRemoved(_arg_1:Event):void
        {
            removeEventListener(Event.ENTER_FRAME, this.onAnim);
            if (stage != null)
            {
                stage.removeEventListener(KeyboardEvent.KEY_DOWN, this.onKeyDown, true);
                stage.removeEventListener(KeyboardEvent.KEY_DOWN, this.onKeyDown, false);
                stage.removeEventListener(KeyboardEvent.KEY_UP, this.onKeyUp, true);
                stage.removeEventListener(KeyboardEvent.KEY_UP, this.onKeyUp, false);
                stage.removeEventListener(MouseEvent.MOUSE_DOWN, this.onStageDown, true);
                stage.removeEventListener(MouseEvent.MOUSE_WHEEL, this.onWheel, true);
                stage.removeEventListener(MouseEvent.MOUSE_MOVE, this.onThumbMove);
                stage.removeEventListener(MouseEvent.MOUSE_UP, this.onThumbUp);
                stage.removeEventListener(Event.RESIZE, this.onResize);
                if (stage.focus == this.search)
                {
                    stage.focus = null;
                };
            };
            if (this.scroller != null)
            {
                this.scroller.detach();
                this.scroller = null;
            };
            this.closeTip();
            if (current == this)
            {
                current = null;
            };
            GamePad.suspended = GamepadPanel.isOpen;
        }

        protected function titleText():String
        {
            return ("Keybinds");
        }

        protected function searchHint():String
        {
            return ("Search keybinds");
        }

        protected function idleNote():String
        {
            return (IDLE_NOTE);
        }

        protected function noteW():int
        {
            return (((W - (OUT * 2)) - (BTN_W * 2)) - 30);
        }

        protected function resetLabel():String
        {
            return ("Reset All");
        }

        protected function searchW():int
        {
            return (W - (OUT * 2));
        }

        protected function columns():int
        {
            return (2);
        }

        protected function listed(_arg_1:String):Boolean
        {
            return (true);
        }

        protected function sections():Array
        {
            return (SECTIONS);
        }

        private function onResize(_arg_1:Event):void
        {
            this.place();
        }

        private function onBackdrop(_arg_1:MouseEvent):void
        {
            if (this.cancelledByDown)
            {
                this.cancelledByDown = false;
                return;
            };
            if (this.waiting == null)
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

        protected function keys():Object
        {
            try
            {
                return (this.game.litePreference.data.keys);
            }
            catch(e:Error)
            {
            };
            return ({});
        }

        protected function isStaff():Boolean
        {
            var _local_1:Object;
            try
            {
                _local_1 = getDefinitionByName("Game");
                return (int(_local_1.objLogin.iAccess) >= 30);
            }
            catch(e:Error)
            {
            };
            return (false);
        }

        protected function layout():void
        {
            this.buildChrome();
            var _local_1:Sprite = new Sprite();
            _local_1.graphics.lineStyle(1, 0x3A3A3A, 1, true);
            _local_1.graphics.beginFill(657930);
            _local_1.graphics.drawRoundRect(0, 0, this.searchW(), SEARCH_H, SEARCH_H, SEARCH_H);
            _local_1.graphics.endFill();
            _local_1.x = OUT;
            _local_1.y = SEARCH_Y;
            this.win.addChild(_local_1);
            var _local_2:Shape = new Shape();
            _local_2.graphics.lineStyle(2, 0x8A8A8A, 1, true);
            _local_2.graphics.drawCircle(15, 12, 5);
            _local_2.graphics.moveTo(19, 16);
            _local_2.graphics.lineTo(23, 20);
            _local_1.addChild(_local_2);
            this.placeholder = MailArt.tf(13, 0x777777);
            this.placeholder.text = this.searchHint();
            this.placeholder.x = 30;
            this.placeholder.y = Math.round(((SEARCH_H - this.placeholder.height) / 2));
            _local_1.addChild(this.placeholder);
            this.search = new TextField();
            this.search.type = TextFieldType.INPUT;
            this.search.defaultTextFormat = new TextFormat("Arial", 13, 0xFFFFFF);
            this.search.x = 30;
            this.search.width = (this.searchW() - 40);
            this.search.height = 20;
            this.search.y = Math.round(((SEARCH_H - 20) / 2));
            this.search.addEventListener(Event.CHANGE, this.onSearch, false, 0, true);
            _local_1.addChild(this.search);
            var _local_3:Shape = new Shape();
            _local_3.graphics.beginFill(657930);
            _local_3.graphics.lineStyle(1, 0x2A2A2A, 1, true);
            _local_3.graphics.drawRoundRect(OUT, WELL_Y, (W - (OUT * 2)), this.wellH, 12, 12);
            _local_3.graphics.endFill();
            _local_3.filters = [new DropShadowFilter(2, 90, 0, 0.5, 4, 4, 1, 1, true)];
            this.win.addChild(_local_3);
            this.viewMask.graphics.beginFill(0);
            this.viewMask.graphics.drawRect((OUT + 1), (WELL_Y + 1), ((W - (OUT * 2)) - 2), this.viewH);
            this.viewMask.graphics.endFill();
            this.win.addChild(this.viewMask);
            this.content.mask = this.viewMask;
            this.win.addChild(this.content);
            _local_3.visible = true;
            this.track.x = (((W - OUT) - (PAD / 2)) - BAR_W);
            this.track.y = (WELL_Y + 6);
            this.track.addEventListener(MouseEvent.MOUSE_DOWN, this.onTrackDown, false, 0, true);
            this.thumb.buttonMode = true;
            this.thumb.addEventListener(MouseEvent.MOUSE_DOWN, this.onThumbDown, false, 0, true);
            this.win.addChild(this.track);
            this.track.addChild(this.thumb);
            this.note = MailArt.tf(11, 0x8A8A8A);
            this.note.filters = [textShadow()];
            this.win.addChild(this.note);
            var _local_4:int = ((WELL_Y + this.wellH) + 10);
            this.resetBtn = new VolumeButton(BTN_W, this.btnH, this.resetLabel());
            this.resetBtn.x = (((W - OUT) - (BTN_W * 2)) - 12);
            this.resetBtn.y = _local_4;
            this.resetBtn.addEventListener(MouseEvent.CLICK, this.onReset, false, 0, true);
            this.win.addChild(this.resetBtn);
            this.doneBtn = new VolumeButton(BTN_W, this.btnH, "Done");
            this.doneBtn.x = ((W - OUT) - BTN_W);
            this.doneBtn.y = _local_4;
            this.doneBtn.addEventListener(MouseEvent.CLICK, this.onCloseClick, false, 0, true);
            this.win.addChild(this.doneBtn);
            if (this.m)
            {
                TouchTargets.pad(this.resetBtn);
                TouchTargets.pad(this.doneBtn);
            };
            this.setNote(this.idleNote(), 0x8A8A8A);
            this.scroller = TouchScroll.attach(this.content, this.getPos, this.setPos, this.getMax);
            this.build();
            this.place();
            this.startAnim();
        }

        protected function setNote(_arg_1:String, _arg_2:uint):void
        {
            this.note.textColor = _arg_2;
            this.note.text = _arg_1;
            MailArt.fit(this.note, this.noteW());
            this.note.x = (OUT + 4);
            this.note.y = (((WELL_Y + this.wellH) + 10) + Math.round(((this.btnH - this.note.height) / 2)));
        }

        protected function build():void
        {
            var _local_9:Array;
            var _local_10:Array;
            var _local_11:String;
            var _local_12:RowHeader;
            var _local_13:int;
            var _local_14:int;
            var _local_15:int;
            var _local_16:TextField;
            this.closeTip();
            this.stopWaiting(false);
            while (this.content.numChildren > 0)
            {
                this.content.removeChildAt(0);
            };
            this.pills = {};
            var _local_1:String = ((this.search != null) ? this.search.text.toLowerCase() : "");
            this.placeholder.visible = (_local_1.length == 0);
            var _local_2:Boolean = this.isStaff();
            var _local_3:int = ((((W - (OUT * 2)) - (PAD * 2)) - BAR_W) - 6);
            var _local_4:int = this.columns();
            var _local_5:int = int(int(((_local_3 - (COL_GAP * (_local_4 - 1))) / _local_4)));
            var _local_6:int = (OUT + PAD);
            var _local_7:int = (WELL_Y + 6);
            var _local_8:Object = {};
            for each (_local_9 in this.sections())
            {
                _local_10 = [];
                for each (_local_11 in _local_9[1])
                {
                    if (_local_8[_local_11] != true)
                    {
                        if (!((_local_11.indexOf("@ Debugger") == 0) && (!(_local_2))))
                        {
                            if (this.listed(_local_11))
                            {
                                if (!((_local_1.length > 0) && (_local_11.toLowerCase().indexOf(_local_1) < 0)))
                                {
                                    _local_10.push(_local_11);
                                    _local_8[_local_11] = true;
                                };
                            };
                        };
                    };
                };
                if (_local_10.length != 0)
                {
                    _local_12 = new RowHeader(_local_9[0], _local_3);
                    _local_12.x = _local_6;
                    _local_12.y = _local_7;
                    this.content.addChild(_local_12);
                    _local_7 = (_local_7 + (RowHeader.H + 2));
                    _local_13 = 0;
                    while (_local_13 < _local_10.length)
                    {
                        _local_14 = (_local_13 % _local_4);
                        _local_15 = (_local_7 + (int((_local_13 / _local_4)) * this.rowH));
                        this.buildRow(_local_10[_local_13], (_local_6 + (_local_14 * (_local_5 + COL_GAP))), _local_15, _local_5);
                        _local_13++;
                    };
                    _local_7 = (_local_7 + ((int((((_local_10.length + _local_4) - 1) / _local_4)) * this.rowH) + 6));
                };
            };
            if (_local_7 == (WELL_Y + 6))
            {
                _local_16 = MailArt.tf(13, 0x8A8A8A);
                _local_16.text = (('Nothing matches "' + this.search.text) + '".');
                _local_16.x = Math.round(((W / 2) - (_local_16.width / 2)));
                _local_16.y = (WELL_Y + 30);
                this.content.addChild(_local_16);
                _local_7 = (_local_7 + 60);
            };
            this.contentH = (_local_7 - WELL_Y);
            this.setPos(Math.min(this.pos, this.getMax()));
            this.drawBar();
        }

        protected function buildRow(_arg_1:String, _arg_2:int, _arg_3:int, _arg_4:int):void
        {
            var _local_5:Sprite = new Sprite();
            _local_5.name = _arg_1;
            _local_5.x = _arg_2;
            _local_5.y = _arg_3;
            _local_5.graphics.beginFill(0, 0);
            _local_5.graphics.drawRect(0, 0, _arg_4, this.rowH);
            _local_5.graphics.endFill();
            _local_5.addEventListener(MouseEvent.ROLL_OVER, this.onRowOver, false, 0, true);
            _local_5.addEventListener(MouseEvent.ROLL_OUT, this.onRowOut, false, 0, true);
            this.content.addChild(_local_5);
            var _local_6:TextField = MailArt.tf(13, 15919317, true);
            _local_6.filters = [textShadow()];
            _local_6.text = _arg_1;
            MailArt.fit(_local_6, ((_arg_4 - PILL_W) - 12));
            _local_6.x = 4;
            _local_6.y = Math.round(((this.rowH - _local_6.height) / 2));
            _local_5.addChild(_local_6);
            var _local_7:VolumeButton = new VolumeButton(PILL_W, this.pillH, "", 12);
            _local_7.name = _arg_1;
            _local_7.x = (_arg_4 - PILL_W);
            _local_7.y = Math.round(((this.rowH - this.pillH) / 2));
            _local_7.addEventListener(MouseEvent.CLICK, this.onPill, false, 0, true);
            if (this.m)
            {
                TouchTargets.pad(_local_7);
            };
            _local_5.addChild(_local_7);
            this.pills[_arg_1] = _local_7;
            this.showKey(_arg_1);
        }

        private function showKey(_arg_1:String):void
        {
            var _local_2:VolumeButton = this.pills[_arg_1];
            if (_local_2 == null)
            {
                return;
            };
            var _local_3:* = this.keys()[_arg_1];
            _local_2.selected = (_arg_1 == this.waiting);
            if (_arg_1 == this.waiting)
            {
                _local_2.label = "Press a key...";
            }
            else
            {
                _local_2.label = (((_local_3 == null) || (int(_local_3) == 0)) ? "Not set" : keyLabel(uint(_local_3)));
            };
            _local_2.dim = ((!(_arg_1 == this.waiting)) && ((_local_3 == null) || (int(_local_3) == 0)));
        }

        protected function onRowOver(_arg_1:MouseEvent):void
        {
            if (this.waiting != null)
            {
                return;
            };
            var _local_2:String = DESC[DisplayObject(_arg_1.currentTarget).name];
            if (_local_2 != null)
            {
                this.setNote(_local_2, 13221806);
            };
        }

        protected function onRowOut(_arg_1:MouseEvent):void
        {
            if (this.waiting == null)
            {
                this.setNote(this.idleNote(), 0x8A8A8A);
            };
        }

        protected function closeTip():void
        {
            try
            {
                this.game.ui.ToolTip.close();
            }
            catch(err:Error)
            {
            };
        }

        private function onPill(_arg_1:MouseEvent):void
        {
            var _local_2:String = DisplayObject(_arg_1.currentTarget).name;
            if (this.waiting == _local_2)
            {
                this.stopWaiting(true);
                return;
            };
            this.stopWaiting(false);
            this.swallowUp = -1;
            this.waiting = _local_2;
            this.showKey(_local_2);
            this.setNote((("Press a key for " + _local_2) + ". Enter cancels; Backspace clears it."), MailArt.GOLD);
            if (((!(stage == null)) && (stage.focus == this.search)))
            {
                stage.focus = null;
            };
        }

        private function stopWaiting(_arg_1:Boolean):void
        {
            if (this.waiting == null)
            {
                return;
            };
            var _local_2:String = this.waiting;
            this.waiting = null;
            this.showKey(_local_2);
            if (_arg_1)
            {
                this.setNote(this.idleNote(), 0x8A8A8A);
            };
        }

        private function onStageDown(_arg_1:MouseEvent):void
        {
            if (this.waiting == null)
            {
                return;
            };
            var _local_2:DisplayObject = (_arg_1.target as DisplayObject);
            var _local_3:VolumeButton = this.pills[this.waiting];
            if ((((!(_local_3 == null)) && (!(_local_2 == null))) && ((_local_2 == _local_3) || (_local_3.contains(_local_2)))))
            {
                return;
            };
            this.stopWaiting(true);
            this.cancelledByDown = true;
        }

        private function onKeyDown(_arg_1:KeyboardEvent):void
        {
            var _local_3:uint;
            var _local_4:String;
            var _local_5:Object;
            var _local_6:String;
            if (this.waiting == null)
            {
                if (((this.swallowUp >= 0) && (_arg_1.keyCode == this.swallowUp)))
                {
                    _arg_1.stopImmediatePropagation();
                    return;
                };
                if (((_arg_1.keyCode == Keyboard.ESCAPE) && ((stage == null) || (!(stage.focus == this.search)))))
                {
                    _arg_1.stopImmediatePropagation();
                    this.close();
                };
                return;
            };
            _arg_1.preventDefault();
            _arg_1.stopImmediatePropagation();
            this.swallowUp = _arg_1.keyCode;
            var _local_2:String = this.waiting;
            if (((_arg_1.keyCode == Keyboard.ENTER) || (_arg_1.keyCode == 191)))
            {
                this.stopWaiting(true);
                return;
            };
            this.waiting = null;
            if (((_arg_1.keyCode == Keyboard.BACKSPACE) || (_arg_1.keyCode == Keyboard.DELETE)))
            {
                this.saveKey(_local_2, 0);
                this.keys()[_local_2] = null;
                this.setNote((_local_2 + " is no longer bound."), 0x8A8A8A);
            }
            else
            {
                _local_3 = _arg_1.keyCode;
                if (((_local_3 >= 96) && (_local_3 <= 105)))
                {
                    _local_3 = (_local_3 - 48);
                };
                this.saveKey(_local_2, _local_3);
                _local_4 = null;
                _local_5 = this.keys();
                for (_local_6 in _local_5)
                {
                    if ((((!(_local_6 == _local_2)) && (!(_local_5[_local_6] == null))) && (int(_local_5[_local_6]) == int(_local_3))))
                    {
                        _local_4 = _local_6;
                        break;
                    };
                };
                if (_local_4 != null)
                {
                    this.setNote((((keyLabel(_local_3) + " is also used by ") + _local_4) + "."), 16751226);
                }
                else
                {
                    this.setNote((((_local_2 + " set to ") + keyLabel(_local_3)) + "."), 10477690);
                };
            };
            try
            {
                this.game.litePreference.flush();
            }
            catch(err:Error)
            {
            };
            this.showKey(_local_2);
        }

        private function saveKey(name:String, code:uint):void
        {
            var oh:Object;
            try
            {
                oh = getDefinitionByName("liteAssets.handlers.optionHandler");
                oh.key(this.game, name, code);
            }
            catch(err:Error)
            {
                keys()[name] = code;
            };
        }

        private function onKeyUp(_arg_1:KeyboardEvent):void
        {
            if (((this.swallowUp < 0) || (!(_arg_1.keyCode == this.swallowUp))))
            {
                return;
            };
            this.swallowUp = -1;
            _arg_1.stopImmediatePropagation();
        }

        private function onSearch(_arg_1:Event):void
        {
            this.pos = 0;
            this.build();
        }

        protected function onReset(e:MouseEvent):void
        {
            this.stopWaiting(true);
            var cls:Class;
            try
            {
                cls = (getDefinitionByName("ModalMC") as Class);
            }
            catch(err:Error)
            {
                cls = null;
            };
            if (cls == null)
            {
                this.doReset({"accept":true});
                return;
            };
            var modal:* = new (cls)();
            this.game.stage.addChild(modal);
            modal.init({
                "strBody":"Reset every keybind to its default?",
                "params":{},
                "callback":this.doReset,
                "glow":"red,medium",
                "greedy":true
            });
        }

        private function doReset(_arg_1:Object):void
        {
            var _local_2:int;
            var _local_3:TextField;
            if (((_arg_1 == null) || (!(_arg_1.accept))))
            {
                return;
            };
            try
            {
                this.game.initKeybindPref(true);
                _local_2 = 0;
                while (_local_2 < 6)
                {
                    _local_3 = (this.game.ui.mcInterface.getChildByName(("keyA" + _local_2)) as TextField);
                    if (_local_3 != null)
                    {
                        _local_3.text = String((_local_2 + 1));
                        _local_3.mouseEnabled = false;
                    };
                    _local_2++;
                };
                this.game.litePreference.flush();
            }
            catch(err:Error)
            {
            };
            this.setNote("All keybinds reset to default.", 10477690);
            this.build();
        }

        private function getMax():Number
        {
            return (Math.max(0, (this.contentH - this.viewH)));
        }

        private function getPos():Number
        {
            return (this.pos);
        }

        private function setPos(_arg_1:Number):void
        {
            this.pos = Math.max(0, Math.min(this.getMax(), _arg_1));
            this.content.y = -(Math.round(this.pos));
            this.placeThumb();
        }

        private function onWheel(_arg_1:MouseEvent):void
        {
            if (((stage == null) || (!(this.viewMask.getBounds(stage).contains(_arg_1.stageX, _arg_1.stageY)))))
            {
                return;
            };
            this.setPos((this.pos - ((_arg_1.delta * WHEEL_ROW) / 3)));
        }

        private function drawBar():void
        {
            var _local_1:int = (this.viewH - 12);
            this.track.graphics.clear();
            this.thumb.graphics.clear();
            this.track.visible = (this.getMax() > 0);
            if (!this.track.visible)
            {
                return;
            };
            this.track.graphics.beginFill(0x1A1A1A);
            this.track.graphics.drawRoundRect(0, 0, BAR_W, _local_1, BAR_W, BAR_W);
            this.track.graphics.endFill();
            var _local_2:int = int(Math.max(28, int(((_local_1 * this.viewH) / this.contentH))));
            var _local_3:Matrix = new Matrix();
            _local_3.createGradientBox(BAR_W, _local_2, 0, 0, 0);
            this.thumb.graphics.lineStyle(1, 13145646, 1, true);
            this.thumb.graphics.beginGradientFill(GradientType.LINEAR, [14827823, 9312786], [1, 1], [0, 0xFF], _local_3);
            this.thumb.graphics.drawRoundRect(0, 0, BAR_W, _local_2, BAR_W, BAR_W);
            this.thumb.graphics.endFill();
            this.placeThumb();
        }

        private function placeThumb():void
        {
            if (((!(this.track.visible)) || (this.getMax() <= 0)))
            {
                return;
            };
            var _local_1:Number = ((this.viewH - 12) - this.thumb.height);
            this.thumb.y = Math.round(((_local_1 * this.pos) / this.getMax()));
        }

        private function onThumbDown(_arg_1:MouseEvent):void
        {
            _arg_1.stopPropagation();
            this.dragOff = (this.track.mouseY - this.thumb.y);
            stage.addEventListener(MouseEvent.MOUSE_MOVE, this.onThumbMove, false, 0, true);
            stage.addEventListener(MouseEvent.MOUSE_UP, this.onThumbUp, false, 0, true);
        }

        private function onThumbMove(_arg_1:MouseEvent):void
        {
            var _local_2:Number = ((this.viewH - 12) - this.thumb.height);
            if (_local_2 <= 0)
            {
                return;
            };
            this.setPos((((this.track.mouseY - this.dragOff) / _local_2) * this.getMax()));
            _arg_1.updateAfterEvent();
        }

        private function onThumbUp(_arg_1:MouseEvent):void
        {
            this.dragOff = -1;
            if (stage == null)
            {
                return;
            };
            stage.removeEventListener(MouseEvent.MOUSE_MOVE, this.onThumbMove);
            stage.removeEventListener(MouseEvent.MOUSE_UP, this.onThumbUp);
        }

        private function onTrackDown(_arg_1:MouseEvent):void
        {
            if (_arg_1.target == this.thumb)
            {
                return;
            };
            this.setPos((this.pos + (((this.track.mouseY < this.thumb.y) ? -(this.viewH) : this.viewH) * 0.9)));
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
                this.bg.frame.width = W;
                this.bg.frame.height = H;
                this.bg.bg.width = (W - 12);
                this.bg.bg.height = (H - 10);
                this.bg.btnClose.x = (W - 31);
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
                this.bg.tTitle.text = this.titleText();
                this.bg.tTitle.textColor = 0xFFFFFF;
                this.bg.tTitle.x = int(((W / 2) - (this.bg.tTitle.width / 2)));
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
            _local_3.createGradientBox(W, H, (Math.PI / 2), 0, 0);
            _local_2.lineStyle(2, MailArt.TRIM, 1, true);
            _local_2.beginGradientFill(GradientType.LINEAR, [0x222222, 0x141414], [1, 1], [0, 0xFF], _local_3);
            _local_2.drawRoundRect(0, 0, W, H, 12, 12);
            _local_2.endFill();
            this.win.addChildAt(_local_1, 0);
            var _local_4:TextField = MailArt.tf(14, 0xFFFFFF, true);
            _local_4.filters = [textShadow()];
            _local_4.text = this.titleText();
            _local_4.x = int(((W / 2) - (_local_4.width / 2)));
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
            var _local_3:int = int(Math.round(((_local_1 - W) / 2)));
            var _local_4:int = int(Math.round(((_local_2 - H) / 2)));
            if ((((_local_4 + H) > 500) && (H <= 500)))
            {
                _local_4 = (500 - H);
            };
            this.win.x = (-(W) / 2);
            this.win.y = (-(H) / 2);
            this.pivot.x = (_local_3 + (W / 2));
            this.pivot.y = (_local_4 + (H / 2));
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

