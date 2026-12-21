// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.draw.SearchAssist

package liteAssets.draw
{
    import flash.display.MovieClip;
    import flash.display.Sprite;
    import flash.text.TextField;
    import flash.display.Stage;
    import flash.display.Graphics;
    import flash.display.DisplayObject;
    import flash.events.Event;
    import flash.events.FocusEvent;
    import flash.events.MouseEvent;
    import flash.events.KeyboardEvent;
    import flash.events.TextEvent;
    import flash.display.*;
    import flash.events.*;
    import flash.text.*;
    import flash.ui.*;

    public class SearchAssist 
    {

        private static const CLEAR_W:int = 22;
        private static var current:SearchAssist;

        private var game:MovieClip;
        private var box:Sprite;
        private var tf:TextField;
        private var clearBtn:Sprite;
        private var st:Stage;
        private var pendingChar:String;

        public function SearchAssist(_arg_1:MovieClip, _arg_2:Sprite, _arg_3:TextField, _arg_4:TextField, _arg_5:Number, _arg_6:Number, _arg_7:uint)
        {
            this.game = _arg_1;
            this.box = _arg_2;
            this.tf = _arg_3;
            if (_arg_4 != null)
            {
                _arg_4.mouseEnabled = false;
            };
            this.clearBtn = new Sprite();
            this.clearBtn.buttonMode = true;
            var _local_8:Graphics = this.clearBtn.graphics;
            _local_8.beginFill(_arg_7);
            _local_8.drawRect(0, 0, CLEAR_W, (_arg_6 - 4));
            _local_8.endFill();
            var _local_9:Number = (CLEAR_W / 2);
            var _local_10:Number = ((_arg_6 - 4) / 2);
            _local_8.lineStyle(2, 0x999999, 1, true);
            _local_8.moveTo((_local_9 - 4), (_local_10 - 4));
            _local_8.lineTo((_local_9 + 4), (_local_10 + 4));
            _local_8.moveTo((_local_9 + 4), (_local_10 - 4));
            _local_8.lineTo((_local_9 - 4), (_local_10 + 4));
            this.clearBtn.x = ((_arg_5 - CLEAR_W) - 2);
            this.clearBtn.y = 2;
            this.clearBtn.visible = (_arg_3.length > 0);
            _arg_2.addChild(this.clearBtn);
            _arg_2.addEventListener(MouseEvent.MOUSE_DOWN, this.onBoxDown, false, 0, false);
            this.clearBtn.addEventListener(MouseEvent.CLICK, this.onClear, false, 0, false);
            _arg_3.addEventListener(Event.CHANGE, this.onChange, false, 0, false);
            _arg_3.addEventListener(KeyboardEvent.KEY_DOWN, this.onKey, false, 0, false);
            _arg_3.addEventListener(TextEvent.TEXT_INPUT, this.onTextInput, false, 100, false);
            _arg_3.addEventListener(FocusEvent.FOCUS_IN, this.onFocusIn, false, 0, false);
            _arg_2.addEventListener(Event.ADDED_TO_STAGE, this.onAdded, false, 0, false);
            _arg_2.addEventListener(Event.REMOVED_FROM_STAGE, this.onRemoved, false, 0, false);
            if (((current == null) || (!(current.live()))))
            {
                current = this;
            };
            if (_arg_2.stage != null)
            {
                this.onAdded(null);
            };
        }

        public static function attach(_arg_1:MovieClip, _arg_2:Sprite, _arg_3:TextField, _arg_4:TextField, _arg_5:Number, _arg_6:Number, _arg_7:uint):SearchAssist
        {
            return (new SearchAssist(_arg_1, _arg_2, _arg_3, _arg_4, _arg_5, _arg_6, _arg_7));
        }


        private function live():Boolean
        {
            if (this.box.stage == null)
            {
                return (false);
            };
            var _local_1:DisplayObject = this.box;
            while (_local_1 != null)
            {
                if (!_local_1.visible)
                {
                    return (false);
                };
                _local_1 = _local_1.parent;
            };
            return (true);
        }

        private function onAdded(_arg_1:Event):void
        {
            if (this.st != null)
            {
                return;
            };
            this.st = this.box.stage;
            this.st.addEventListener(MouseEvent.MOUSE_DOWN, this.onStageDown, true, 0, false);
            this.st.addEventListener(MouseEvent.MOUSE_DOWN, this.onStageDown, false, 0, false);
            this.st.addEventListener(KeyboardEvent.KEY_DOWN, this.onStageKey, true, 50, false);
            this.st.addEventListener(KeyboardEvent.KEY_DOWN, this.onStageKey, false, 50, false);
        }

        private function onRemoved(_arg_1:Event):void
        {
            if (this.st != null)
            {
                this.st.removeEventListener(MouseEvent.MOUSE_DOWN, this.onStageDown, true);
                this.st.removeEventListener(MouseEvent.MOUSE_DOWN, this.onStageDown, false);
                this.st.removeEventListener(KeyboardEvent.KEY_DOWN, this.onStageKey, true);
                this.st.removeEventListener(KeyboardEvent.KEY_DOWN, this.onStageKey, false);
                if (this.st.focus == this.tf)
                {
                    this.st.focus = null;
                };
            };
            this.st = null;
            if (current == this)
            {
                current = null;
            };
        }

        private function onFocusIn(_arg_1:FocusEvent):void
        {
            current = this;
        }

        private function onBoxDown(_arg_1:MouseEvent):void
        {
            if (((this.st == null) || (_arg_1.target == this.tf)))
            {
                return;
            };
            var _local_2:DisplayObject = (_arg_1.target as DisplayObject);
            if (((!(_local_2 == null)) && ((_local_2 == this.clearBtn) || (this.clearBtn.contains(_local_2)))))
            {
                return;
            };
            this.st.focus = this.tf;
            this.tf.setSelection(this.tf.length, this.tf.length);
        }

        private function onChange(_arg_1:Event):void
        {
            this.clearBtn.visible = (this.tf.length > 0);
        }

        private function clearText():void
        {
            this.tf.text = "";
            this.tf.dispatchEvent(new Event(Event.CHANGE));
        }

        private function onClear(_arg_1:MouseEvent):void
        {
            this.clearText();
            if (this.st != null)
            {
                this.st.focus = this.tf;
            };
        }

        private function onKey(_arg_1:KeyboardEvent):void
        {
            if (this.st == null)
            {
                return;
            };
            if (_arg_1.keyCode == Keyboard.ENTER)
            {
                this.st.focus = null;
            }
            else
            {
                if (_arg_1.keyCode == Keyboard.ESCAPE)
                {
                    if (this.tf.length > 0)
                    {
                        this.clearText();
                    }
                    else
                    {
                        this.st.focus = null;
                    };
                };
            };
        }

        private function onStageDown(_arg_1:MouseEvent):void
        {
            if (((this.st == null) || (!(this.st.focus == this.tf))))
            {
                return;
            };
            var _local_2:DisplayObject = (_arg_1.target as DisplayObject);
            if (((!(_local_2 == null)) && ((this.box.contains(_local_2)) || ((!(this.game == null)) && (!(this.game.contains(_local_2)))))))
            {
                return;
            };
            this.st.focus = null;
        }

        private function onTextInput(_arg_1:TextEvent):void
        {
            if (this.pendingChar == null)
            {
                return;
            };
            if (_arg_1.text == this.pendingChar)
            {
                _arg_1.preventDefault();
            };
            this.pendingChar = null;
        }

        private function isBoundKey(_arg_1:uint):Boolean
        {
            var _local_3:*;
            var _local_2:Object = (((!(this.game == null)) && (!(this.game.litePreference == null))) ? this.game.litePreference.data.keys : null);
            if (_local_2 == null)
            {
                return (false);
            };
            for each (_local_3 in _local_2)
            {
                if (((!(_local_3 == null)) && (uint(_local_3) == _arg_1)))
                {
                    return (true);
                };
            };
            return (false);
        }

        private function onStageKey(_arg_1:KeyboardEvent):void
        {
            if ((((((!(current == null)) && (!(current == this))) && (current.live())) || (this.st == null)) || (this.st.focus is TextField)))
            {
                return;
            };
            if (((_arg_1.ctrlKey) || (_arg_1.altKey)))
            {
                return;
            };
            var _local_2:uint = _arg_1.charCode;
            if (!((((_local_2 >= 48) && (_local_2 <= 57)) || ((_local_2 >= 65) && (_local_2 <= 90))) || ((_local_2 >= 97) && (_local_2 <= 122))))
            {
                return;
            };
            if (((!(this.live())) || (this.isBoundKey(_arg_1.keyCode))))
            {
                return;
            };
            _arg_1.stopImmediatePropagation();
            current = this;
            this.st.focus = this.tf;
            if (((this.tf.maxChars > 0) && (this.tf.length >= this.tf.maxChars)))
            {
                return;
            };
            this.pendingChar = String.fromCharCode(_local_2);
            this.tf.replaceText(this.tf.length, this.tf.length, this.pendingChar);
            this.tf.setSelection(this.tf.length, this.tf.length);
            this.tf.dispatchEvent(new Event(Event.CHANGE));
            this.box.addEventListener(Event.ENTER_FRAME, this.onPendingDone, false, 0, false);
        }

        private function onPendingDone(_arg_1:Event):void
        {
            this.box.removeEventListener(Event.ENTER_FRAME, this.onPendingDone);
            this.pendingChar = null;
        }


    }
}//package liteAssets.draw

