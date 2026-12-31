// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.draw.packetlogger

package liteAssets.draw
{
    import flash.display.MovieClip;
    import fl.controls.TextInput;
    import fl.controls.TextArea;
    import flash.text.TextFormat;
    import flash.display.Shape;
    import flash.events.MouseEvent;
    import flash.events.KeyboardEvent;
    import flash.display.*;
    import flash.events.*;
    import flash.text.*;

    public class packetlogger extends MovieClip 
    {

        public var btnClose:MovieClip;
        public var input:TextInput;
        public var output:TextArea;
        private var tf:TextFormat = new TextFormat();
        public var r:MovieClip;
        private var alwaysOn:Boolean = false;
        private var scrToBottom:Boolean = false;
        private var jsonLimit:int = 0;
        private var whiteSpace:RegExp = /\s{2,}/gim;
        private var tabPos:int = 0;
        private var separator:RegExp = /[%]+/gim;
        private var gdq:RegExp = /[&quot;]+/gim;
        private var gtrue:RegExp = /[true]+/gim;
        private var gfalse:RegExp = /[false]+/gim;

        public function packetlogger(_arg_1:MovieClip)
        {
            this.visible = false;
            this.r = _arg_1;
            this.r.stage.addChild(this);
            this.name = "packetlogger";
            this.tf.font = "Arial";
            this.tf.size = 18;
            this.output.setStyle("textFormat", this.tf);
            this.tf.size = 25;
            this.input.setStyle("textFormat", this.tf);
            var _local_2:Shape = new Shape();
            _local_2.graphics.beginFill(0xFFFFFF, 0.9);
            _local_2.graphics.drawRect(0, 0, 960, 500);
            _local_2.graphics.endFill();
            var _local_3:* = new MovieClip();
            _local_3.addChild(_local_2);
            this.output.setStyle("upSkin", _local_3);
            _local_2 = new Shape();
            _local_2.graphics.beginFill(0xFFFFFF, 0.9);
            _local_2.graphics.drawRect(0, 0, 960, 40);
            _local_2.graphics.endFill();
            _local_3 = new MovieClip();
            _local_3.addChild(_local_2);
            this.input.setStyle("upSkin", _local_3);
            this.input.addEventListener(KeyboardEvent.KEY_DOWN, this.onInput, false, 0, true);
            this.btnClose.addEventListener(MouseEvent.CLICK, this.onHide, false, 0, true);
        }

        public function onHide(_arg_1:MouseEvent):void
        {
            this.visible = false;
            this.toggle();
        }

        public function onInput(_arg_1:KeyboardEvent):void
        {
            var _local_2:String;
            if (_arg_1.keyCode == 13)
            {
                _local_2 = this.input.text.replace(this.whiteSpace, "");
                if (_local_2.indexOf("/setlimit") == 0)
                {
                    this.regular("This command is currently disabled");
                }
                else
                {
                    switch (_local_2)
                    {
                        case "/help":
                            this.regular("\tCOMMANDS ---");
                            this.regular("\t/help - COMMANDS");
                            this.regular("\t/autoscr - AUTO SCROLL TO BOTTOM (DEFAULT: OFF)");
                            this.regular("\t/clear - CLEARS SCREEN");
                            this.regular("\t/hide - HIDES SCREEN");
                            this.regular("\t/alwayson - ALWAYS LOG EVEN IF HIDDEN");
                            this.regular("\tENTERING ANYTHING WILL SEND TO THE SERVER");
                            break;
                        case "/alwayson":
                            this.alwaysOn = (!(this.alwaysOn));
                            this.regular(("\tALWAYS ON SET TO: " + this.alwaysOn));
                            break;
                        case "/autoscr":
                            this.scrToBottom = (!(this.scrToBottom));
                            this.regular(("\tAUTO SCROLL TO BOTTOM SET TO: " + this.scrToBottom));
                            break;
                        case "/getlimit":
                            this.regular((("\tJSON PRETTY PRINT STRING LIMIT -- " + this.jsonLimit) + " CHARACTERS"));
                            break;
                        case "/clear":
                            this.output.text = "";
                            break;
                        case "/hide":
                            this.visible = false;
                            this.toggle();
                            break;
                        default:
                            if (this.r.world.myAvatar.isStaff())
                            {
                                this.r.sfc.sendString(this.input.text);
                                this.regular(("\tSENT TO SERVER: " + this.input.text));
                            };
                    };
                };
                this.input.text = "";
                if (this.scrToBottom)
                {
                    this.output.verticalScrollPosition = this.output.maxVerticalScrollPosition;
                };
            };
        }

        public function cleanup():void
        {
            if ((this.parent as MovieClip) != null)
            {
                (this.parent as MovieClip).removeChild(this);
            };
            this.input.removeEventListener(KeyboardEvent.KEY_DOWN, this.onInput);
            this.r.sfc.removeEventListener("onDebugMessage", this.onLogger);
            this.r.sfc.debug = false;
            this.r.pLoggerUI = null;
        }

        public function getTabs():String
        {
            var _local_1:* = "";
            var _local_2:int;
            while (_local_2 < this.tabPos)
            {
                _local_1 = (_local_1 + "    ");
                _local_2++;
            };
            return (_local_1);
        }

        public function color(_arg_1:String, _arg_2:String):String
        {
            return (((('<font face="Arial" size="20" color="' + _arg_2) + '">') + _arg_1) + "</font>");
        }

        public function tab(_arg_1:String):void
        {
            this.output.htmlText = (this.output.htmlText + ((('<font face="Arial" size="20">' + this.getTabs()) + _arg_1) + "</font>"));
            if (this.scrToBottom)
            {
                this.output.verticalScrollPosition = this.output.textField.maxScrollV;
            };
        }

        public function noTab(_arg_1:String):void
        {
            this.output.htmlText = (this.output.htmlText + (('<font face="Arial" size="20">' + _arg_1) + "</font>"));
            if (this.scrToBottom)
            {
                this.output.verticalScrollPosition = this.output.textField.maxScrollV;
            };
        }

        public function regular(_arg_1:String):void
        {
            this.output.appendText((_arg_1 + "\n"));
        }

        public function parse(_arg_1:*):String
        {
            var _local_3:*;
            var _local_6:*;
            this.tabPos++;
            var _local_2:int;
            for (_local_3 in _arg_1)
            {
                _local_2++;
            };
            if (_local_2 == 0)
            {
                this.tabPos--;
                return (" {}");
            };
            var _local_4:int;
            var _local_5:* = " {\n";
            for (_local_6 in _arg_1)
            {
                _local_5 = (_local_5 + (this.getTabs() + (('"' + this.color(_local_6, "#BF40BF")) + '":')));
                if ((_arg_1[_local_6] is String))
                {
                    _local_5 = (_local_5 + ((' "' + this.color(_arg_1[_local_6], "#FF0000")) + '"'));
                }
                else
                {
                    if (((_arg_1[_local_6] is Number) || (_arg_1[_local_6] is Boolean)))
                    {
                        _local_5 = (_local_5 + (" " + this.color(_arg_1[_local_6], "#FF0000")));
                    }
                    else
                    {
                        if (((_arg_1[_local_6] is Object) || (_arg_1[_local_6] is Array)))
                        {
                            _local_5 = (_local_5 + this.parse(_arg_1[_local_6]));
                        }
                        else
                        {
                            _local_5 = (_local_5 + (" " + this.color(_arg_1[_local_6], "#FF0000")));
                        };
                    };
                };
                if ((_local_4 + 1) != _local_2)
                {
                    _local_5 = (_local_5 + ",");
                };
                _local_5 = (_local_5 + "\n");
                _local_4++;
            };
            this.tabPos--;
            _local_5 = (_local_5 + (this.getTabs() + "}"));
            return (_local_5);
        }

        internal function raw_parse(_arg_1:*):String
        {
            var _local_3:*;
            var _local_6:*;
            this.tabPos++;
            var _local_2:int;
            for (_local_3 in _arg_1)
            {
                _local_2++;
            };
            if (_local_2 == 0)
            {
                this.tabPos--;
                return (" {}");
            };
            var _local_4:int;
            var _local_5:* = " {\n";
            for (_local_6 in _arg_1)
            {
                _local_5 = (_local_5 + (this.getTabs() + (('"' + _local_6) + '":')));
                if ((_arg_1[_local_6] is String))
                {
                    _local_5 = (_local_5 + ((' "' + _arg_1[_local_6]) + '"'));
                }
                else
                {
                    if (((_arg_1[_local_6] is Number) || (_arg_1[_local_6] is Boolean)))
                    {
                        _local_5 = (_local_5 + (" " + _arg_1[_local_6]));
                    }
                    else
                    {
                        if (((_arg_1[_local_6] is Object) || (_arg_1[_local_6] is Array)))
                        {
                            _local_5 = (_local_5 + this.raw_parse(_arg_1[_local_6]));
                        }
                        else
                        {
                            _local_5 = (_local_5 + (" " + _arg_1[_local_6]));
                        };
                    };
                };
                if ((_local_4 + 1) != _local_2)
                {
                    _local_5 = (_local_5 + ",");
                };
                _local_5 = (_local_5 + "\n");
                _local_4++;
            };
            this.tabPos--;
            _local_5 = (_local_5 + (this.getTabs() + "}"));
            return (_local_5);
        }

        private function fixHTML(_arg_1:String):String
        {
            var _local_2:RegExp = /[<]+/gim;
            var _local_3:RegExp = /[>]+/gim;
            var _local_4:RegExp = /[&]+/gim;
            var _local_5:RegExp = /["]+/gim;
            var _local_6:RegExp = /[']+/gim;
            _arg_1 = _arg_1.replace(_local_2, "&lt;");
            _arg_1 = _arg_1.replace(_local_3, "&gt;");
            _arg_1 = _arg_1.replace(_local_4, "&amp;");
            _arg_1 = _arg_1.replace(_local_5, "&quot;");
            return (_arg_1.replace(_local_6, "&apos;"));
        }

        public function onLogger(_arg_1:*):void
        {
            var _local_3:*;
            var _local_2:* = _arg_1.params.message;
            if (_local_2.indexOf("[ RECEIVED ]:") == 0)
            {
                _local_3 = (_local_2.substr((_local_2.indexOf("]: ") + 3), (_local_2.lastIndexOf(", (len:") - 14)) + "\n");
                if (_local_3.length > this.jsonLimit)
                {
                    if (_local_3.indexOf("%") != -1)
                    {
                        this.regular(("\t" + _local_3));
                    }
                    else
                    {
                        this.regular(this.raw_parse(JSON.parse(_local_3)));
                    };
                }
                else
                {
                    this.noTab(this.parse(JSON.parse(_local_3)));
                };
                this.tabPos = 0;
            }
            else
            {
                _local_3 = _local_2.substr((_local_2.indexOf("]: ") + 3), _local_2.length);
                if (_local_3.length > this.jsonLimit)
                {
                    this.regular(("\t" + _local_3));
                }
                else
                {
                    if (((!(_local_3.indexOf("%") == -1)) && (_local_3.length <= this.jsonLimit)))
                    {
                        _local_3 = this.fixHTML(_local_3);
                        _local_3 = this.color(_local_3, "#BF40BF");
                        _local_3 = _local_3.replace(this.separator, this.color("%", "#FF0000"));
                    };
                    this.noTab(("<br>" + _local_3));
                };
            };
            if (this.scrToBottom)
            {
                this.output.verticalScrollPosition = this.output.maxVerticalScrollPosition;
            };
        }

        public function toggle():void
        {
            this.r.stage.focus = null;
            if (!this.alwaysOn)
            {
                if (this.visible)
                {
                    this.r.sfc.addEventListener("onDebugMessage", this.onLogger, false, 0, true);
                    this.r.sfc.debug = true;
                }
                else
                {
                    this.r.sfc.removeEventListener("onDebugMessage", this.onLogger);
                    this.r.sfc.debug = false;
                };
            };
        }


    }
}//package liteAssets.draw

