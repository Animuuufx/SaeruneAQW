// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.mobile.TurnInStepper

package liteAssets.mobile
{
    import flash.display.Sprite;
    import flash.text.TextField;
    import flash.utils.Timer;
    import flash.display.Stage;
    import flash.display.DisplayObjectContainer;
    import flash.geom.Rectangle;
    import flash.display.DisplayObject;
    import flash.text.TextFormat;
    import flash.events.KeyboardEvent;
    import flash.events.FocusEvent;
    import flash.events.MouseEvent;
    import flash.events.TimerEvent;
    import flash.events.Event;
    import flash.display.*;
    import flash.events.*;
    import flash.text.*;
    import liteAssets.draw.*;
    import flash.utils.*;

    public class TurnInStepper extends Sprite 
    {

        private static const GAP:Number = 4;
        private static const ROW_GAP:Number = 6;
        private static const FW_K:Number = 1.27;
        private static const MW_K:Number = 1.36;

        private var maxVal:int;
        private var val:int = 1;
        private var label:TextField;
        private var baseLabel:String;
        private var field:TextField;
        private var repeat:Timer;
        private var step:int = 0;
        private var upStage:Stage;
        private var minusB:QuestButton;
        private var plusB:QuestButton;
        private var maxB:QuestButton;
        private var h:Number;

        public function TurnInStepper(_arg_1:int, _arg_2:TextField, _arg_3:Number=0)
        {
            var _local_4:Number;
            var _local_5:Number;
            var _local_6:Number;
            super();
            this.maxVal = Math.max(1, _arg_1);
            this.label = _arg_2;
            this.baseLabel = ((_arg_2 != null) ? _arg_2.text : "");
            if (Mobile.active)
            {
                this.h = Mobile.touchPx(7);
                if (((_arg_3 > 0) && (((this.h * ((2 + FW_K) + MW_K)) + (GAP * 3)) > _arg_3)))
                {
                    this.h = Math.floor(((_arg_3 - (GAP * 3)) / ((2 + FW_K) + MW_K)));
                };
                _local_4 = this.h;
                _local_5 = Math.round((this.h * FW_K));
                _local_6 = Math.round((this.h * MW_K));
            }
            else
            {
                this.h = 24;
                _local_4 = 24;
                _local_5 = 40;
                _local_6 = 38;
            };
            var _local_7:int = Math.max(14, Math.round((this.h * 0.5)));
            var _local_8:Number = 0;
            this.minusB = this.makeButton(String.fromCharCode(8722), _local_4, _local_7, _local_8, this.onMinusDown);
            _local_8 = (_local_8 + (_local_4 + GAP));
            this.field = this.makeField(_local_5, _local_8);
            addChild(this.field);
            _local_8 = (_local_8 + (_local_5 + GAP));
            this.plusB = this.makeButton("+", _local_4, _local_7, _local_8, this.onPlusDown);
            _local_8 = (_local_8 + (_local_4 + GAP));
            this.maxB = this.makeButton("Max", _local_6, Math.max(11, Math.round((this.h * 0.32))), _local_8, null);
            this.maxB.addEventListener(MouseEvent.CLICK, this.onMax, false, 0, true);
            this.repeat = new Timer(400, 0);
            this.repeat.addEventListener(TimerEvent.TIMER, this.onRepeat, false, 0, true);
            addEventListener(Event.REMOVED_FROM_STAGE, this.onRemoved, false, 0, true);
            this.refresh();
        }

        public static function create(_arg_1:DisplayObjectContainer, _arg_2:DisplayObject, _arg_3:DisplayObject, _arg_4:int, _arg_5:TextField):TurnInStepper
        {
            var _local_6:DisplayObjectContainer = (_arg_2 as DisplayObjectContainer);
            NativeArt.captureQuestButton(_local_6);
            var _local_7:Rectangle = visual(_arg_2, _arg_1);
            var _local_8:Rectangle = ((_arg_3 != null) ? visual(_arg_3, _arg_1) : null);
            var _local_9:Number = ((_local_8 != null) ? _local_8.x : _local_7.x);
            var _local_10:Number = ((_local_7.x + _local_7.width) + (_local_7.x - _local_9));
            var _local_11:TurnInStepper = new TurnInStepper(_arg_4, _arg_5, (_local_10 - _local_9));
            _arg_1.addChild(_local_11);
            _local_11.place(_local_7, _local_9, _local_10);
            return (_local_11);
        }

        private static function visual(_arg_1:DisplayObject, _arg_2:DisplayObject):Rectangle
        {
            var _local_3:DisplayObjectContainer = (_arg_1 as DisplayObjectContainer);
            var _local_4:Rectangle = ((_local_3 != null) ? NativeArt.artBounds(_local_3, _arg_2) : null);
            return ((_local_4 != null) ? _local_4 : _arg_1.getBounds(_arg_2));
        }


        public function get value():int
        {
            this.commit();
            return (this.val);
        }

        public function destroy():void
        {
            this.stopRepeat();
            this.repeat.removeEventListener(TimerEvent.TIMER, this.onRepeat);
            removeEventListener(Event.REMOVED_FROM_STAGE, this.onRemoved);
            this.field.removeEventListener(KeyboardEvent.KEY_DOWN, this.onKey);
            this.field.removeEventListener(FocusEvent.FOCUS_OUT, this.onFocusOut);
            if (((!(stage == null)) && (stage.focus == this.field)))
            {
                stage.focus = stage;
            };
            this.minusB.destroy();
            this.plusB.destroy();
            this.maxB.destroy();
            if (parent != null)
            {
                parent.removeChild(this);
            };
        }

        private function place(_arg_1:Rectangle, _arg_2:Number, _arg_3:Number):void
        {
            var _local_4:Number = width;
            var _local_5:Number = Math.round((_arg_1.x + ((_arg_1.width - _local_4) / 2)));
            _local_5 = Math.max(_arg_2, Math.min((_arg_3 - _local_4), _local_5));
            x = _local_5;
            y = Math.round(((_arg_1.y - ROW_GAP) - this.h));
        }

        private function makeButton(_arg_1:String, _arg_2:Number, _arg_3:int, _arg_4:Number, _arg_5:Function):QuestButton
        {
            var _local_6:QuestButton = new QuestButton(_arg_1, int(_arg_2), int(this.h), _arg_3);
            _local_6.x = _arg_4;
            if (_arg_5 != null)
            {
                _local_6.addEventListener(MouseEvent.MOUSE_DOWN, _arg_5, false, 0, true);
            };
            addChild(_local_6);
            return (_local_6);
        }

        private function makeField(_arg_1:Number, _arg_2:Number):TextField
        {
            var _local_3:Sprite = new Sprite();
            _local_3.graphics.lineStyle(1, 13673792, 0.55, true);
            _local_3.graphics.beginFill(65793, 0.92);
            _local_3.graphics.drawRoundRect(0.5, 0.5, (_arg_1 - 1), (this.h - 1), 10, 10);
            _local_3.graphics.endFill();
            _local_3.x = _arg_2;
            _local_3.mouseEnabled = false;
            addChild(_local_3);
            var _local_4:TextField = new TextField();
            var _local_5:TextFormat = MailArt.fmt(((Mobile.active) ? Math.max(16, Math.round((this.h * 0.36))) : 16), 0xFFFFFF, true);
            _local_5.align = TextFormatAlign.CENTER;
            _local_4.embedFonts = MailArt.embedded();
            if (_local_4.embedFonts)
            {
                _local_4.antiAliasType = AntiAliasType.ADVANCED;
            };
            _local_4.defaultTextFormat = _local_5;
            _local_4.type = TextFieldType.INPUT;
            _local_4.restrict = "0-9";
            _local_4.maxChars = 4;
            _local_4.text = "Wg";
            _local_4.width = (_arg_1 - 4);
            _local_4.height = (_local_4.textHeight + 4);
            _local_4.text = "";
            _local_4.x = (_arg_2 + 2);
            _local_4.y = Math.round(((this.h - _local_4.height) / 2));
            _local_4.addEventListener(KeyboardEvent.KEY_DOWN, this.onKey, false, 0, true);
            _local_4.addEventListener(FocusEvent.FOCUS_OUT, this.onFocusOut, false, 0, true);
            return (_local_4);
        }

        private function commit():void
        {
            var _local_1:int = int(this.field.text);
            if (_local_1 < 1)
            {
                _local_1 = 1;
            };
            if (_local_1 > this.maxVal)
            {
                _local_1 = this.maxVal;
            };
            if (((!(_local_1 == this.val)) || (!(this.field.text == String(_local_1)))))
            {
                this.val = _local_1;
                this.refresh();
            };
        }

        private function refresh():void
        {
            this.field.text = String(this.val);
            this.minusB.enabled = (this.val > 1);
            this.plusB.enabled = (this.val < this.maxVal);
            this.maxB.enabled = (this.val < this.maxVal);
            if (this.label != null)
            {
                this.label.text = ((this.val > 1) ? (("Turn In " + String.fromCharCode(215)) + this.val) : this.baseLabel);
            };
        }

        private function setVal(_arg_1:int):void
        {
            this.val = Math.max(1, Math.min(this.maxVal, _arg_1));
            this.refresh();
        }

        private function onKey(_arg_1:KeyboardEvent):void
        {
            if (_arg_1.keyCode == 13)
            {
                this.commit();
                if (stage != null)
                {
                    stage.focus = stage;
                };
            };
        }

        private function onFocusOut(_arg_1:FocusEvent):void
        {
            this.commit();
        }

        private function onMax(_arg_1:MouseEvent):void
        {
            this.setVal(this.maxVal);
        }

        private function onMinusDown(_arg_1:MouseEvent):void
        {
            this.startRepeat(-1);
        }

        private function onPlusDown(_arg_1:MouseEvent):void
        {
            this.startRepeat(1);
        }

        private function startRepeat(_arg_1:int):void
        {
            this.commit();
            this.step = _arg_1;
            this.setVal((this.val + _arg_1));
            this.repeat.reset();
            this.repeat.delay = 400;
            this.repeat.start();
            if (((this.upStage == null) && (!(stage == null))))
            {
                this.upStage = stage;
                this.upStage.addEventListener(MouseEvent.MOUSE_UP, this.onUp, false, 0, true);
            };
        }

        private function onRepeat(_arg_1:TimerEvent):void
        {
            if (this.repeat.delay != 80)
            {
                this.repeat.delay = 80;
            };
            this.setVal((this.val + this.step));
        }

        private function onUp(_arg_1:MouseEvent):void
        {
            this.stopRepeat();
        }

        private function stopRepeat():void
        {
            this.repeat.stop();
            if (this.upStage != null)
            {
                this.upStage.removeEventListener(MouseEvent.MOUSE_UP, this.onUp);
                this.upStage = null;
            };
        }

        private function onRemoved(_arg_1:Event):void
        {
            this.stopRepeat();
        }


    }
}//package liteAssets.mobile

