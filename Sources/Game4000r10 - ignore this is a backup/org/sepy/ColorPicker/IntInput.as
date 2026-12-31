// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//org.sepy.ColorPicker.IntInput

package org.sepy.ColorPicker
{
    import flash.display.MovieClip;
    import flash.text.TextField;
    import flash.text.TextFormat;
    import flash.events.Event;
    import flash.display.*;
    import flash.events.*;
    import flash.text.*;
    import liteAssets.draw.*;

    public class IntInput extends MovieClip 
    {

        public var _value:Number;
        private var broadcastMessage:Function;
        private var input:TextField;
        private var tlabel:TextField;
        private var _label:String;
        private var _max:Number;

        public function IntInput(_arg_1:String, _arg_2:String)
        {
            var _local_3:TextFormat = MailArt.fmt(10, 0);
            this.tlabel = new TextField();
            this.tlabel.width = 31;
            this.tlabel.height = 16;
            this.addChildAt(this.tlabel, 1);
            this.tlabel.x = 2;
            this.tlabel.y = 1;
            this.tlabel.embedFonts = MailArt.embedded();
            if (this.tlabel.embedFonts)
            {
                this.tlabel.antiAliasType = AntiAliasType.ADVANCED;
            };
            this.tlabel.defaultTextFormat = _local_3;
            this.tlabel.text = _arg_1;
            this.input = new TextField();
            this.input.height = 16;
            this.input.width = 31;
            this.input.name = "input";
            this.addChildAt(this.input, 2);
            this.input.x = 22;
            this.input.y = 1;
            this.input.type = _arg_2;
            this.input.embedFonts = MailArt.embedded();
            if (this.input.embedFonts)
            {
                this.input.antiAliasType = AntiAliasType.ADVANCED;
            };
            this.input.maxChars = 3;
            this.input.restrict = "[0-9]";
            this.input.defaultTextFormat = _local_3;
            this.input.addEventListener(Event.CHANGE, this.onChanged, false, 0, true);
        }

        public function set value(_arg_1:Number):*
        {
            this._value = _arg_1;
            this.input.text = this._value.toString(10);
        }

        public function get value():Number
        {
            return (this._value);
        }

        private function onChanged(_arg_1:Event):*
        {
            var _local_2:Number = Number(this.input.text);
            if (isNaN(_local_2))
            {
                this.input.text = "0";
            };
            if (_local_2 > this._max)
            {
                this.input.text = this._max.toString();
            };
            this._value = Number(this.input.text);
            MovieClip(parent).changed(this, Number(this.input.text));
        }

        public function set label(_arg_1:String):void
        {
            this._label = _arg_1;
            this.tlabel.text = _arg_1;
        }

        public function get label():String
        {
            return (this._label);
        }

        public function set max(_arg_1:Number):*
        {
            this._max = _arg_1;
        }

        public function get max():Number
        {
            return (this._max);
        }


    }
}//package org.sepy.ColorPicker

