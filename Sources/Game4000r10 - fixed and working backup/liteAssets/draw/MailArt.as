// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.draw.MailArt

package liteAssets.draw
{
    import flash.utils.Dictionary;
    import flash.text.Font;
    import flash.text.TextFormat;
    import flash.text.TextField;
    import flash.display.Graphics;
    import flash.display.Sprite;
    import flash.geom.Matrix;
    import flash.events.MouseEvent;
    import flash.display.DisplayObject;
    import flash.display.MovieClip;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import flash.text.*;
    import flash.utils.*;
    import flash.filters.*;

    public class MailArt 
    {

        public static const GOLD:uint = 0xE0B300;
        public static const TRIM:uint = 13145646;
        private static const MONTHS:Array = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
        private static const MONTHS_LONG:Array = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"];
        private static const IMG_URL_RE:RegExp = /^https?:\/\/[^\s"'<>\[\]]+\.(png|jpe?g|gif)(\?[^\s"'<>\[\]]*)?$/i;
        private static const HTML_TAG_RE:RegExp = /<\s*\/?\s*(p|div|br|strong|b|em|i|u|s|span|ul|ol|li|h[1-6]|a|img|blockquote|pre|code)\b/i;
        private static const HB_SIZES:Array = [24, 21, 18, 16, 14, 13];
        private static const HB_DROP:Object = {
            "script":1,
            "style":1,
            "iframe":1,
            "object":1,
            "embed":1,
            "svg":1
        };
        private static const HB_VOID:Object = {
            "br":1,
            "img":1,
            "hr":1,
            "wbr":1,
            "input":1,
            "meta":1,
            "link":1,
            "area":1,
            "base":1,
            "col":1,
            "source":1,
            "track":1,
            "param":1
        };
        private static const HB_BLOCK:Object = {
            "p":1,
            "div":1,
            "h1":1,
            "h2":1,
            "h3":1,
            "h4":1,
            "h5":1,
            "h6":1,
            "ul":1,
            "ol":1,
            "li":1,
            "blockquote":1,
            "pre":1
        };
        public static var serverOffsetMs:Number = 0;
        private static var hbOut:Array;
        private static var hbBuf:String;
        private static var hbStack:Array;
        private static var hbEdge:Boolean;
        private static var hbImgs:int;
        private static const CTRL_RE:RegExp = /[\r\n\t]/g;
        private static const BI_TAG_RE:RegExp = /<(\/?)(b|i)>/gi;
        private static var faces:Array;
        private static var symFace:Object;
        private static var buttonState:Dictionary = new Dictionary(true);
        private static var iconClassCache:Object = {};


        public static function embedded():Boolean
        {
            var names:Array;
            var all:Boolean;
            var i:int;
            var c:Class;
            if (faces == null)
            {
                faces = [];
                names = ["UIFontReg", "UIFontBold", "UIFontItalic", "UIFontBoldItalic"];
                all = true;
                i = 0;
                while (i < 4)
                {
                    try
                    {
                        c = (getDefinitionByName(names[i]) as Class);
                        Font.registerFont(c);
                        faces[i] = (new (c)() as Font);
                    }
                    catch(e:Error)
                    {
                        faces[i] = null;
                    };
                    if (faces[i] == null)
                    {
                        all = false;
                    };
                    i = (i + 1);
                };
                if (!all)
                {
                    faces.length = 0;
                };
            };
            return (faces.length == 4);
        }

        public static function fmt(_arg_1:int, _arg_2:uint, _arg_3:Boolean=false, _arg_4:Boolean=false):TextFormat
        {
            if (!embedded())
            {
                return (new TextFormat("Arial", _arg_1, _arg_2, _arg_3, _arg_4));
            };
            var _local_5:Font = faces[(((_arg_3) ? 1 : 0) | ((_arg_4) ? 2 : 0))];
            return (new TextFormat(_local_5.fontName, _arg_1, _arg_2, ((_local_5.fontStyle == FontStyle.BOLD) || (_local_5.fontStyle == FontStyle.BOLD_ITALIC)), ((_local_5.fontStyle == FontStyle.ITALIC) || (_local_5.fontStyle == FontStyle.BOLD_ITALIC))));
        }

        public static function sym(size:Object=null, color:Object=null):TextFormat
        {
            var c:Class;
            if (symFace == null)
            {
                try
                {
                    c = (getDefinitionByName("UIFontSym") as Class);
                    Font.registerFont(c);
                    symFace = (new (c)() as Font);
                }
                catch(e:Error)
                {
                    symFace = null;
                };
                if (symFace == null)
                {
                    symFace = false;
                };
            };
            var f:Font = (symFace as Font);
            if (((f == null) || (!(embedded()))))
            {
                return (new TextFormat("Arial", size, color, false, false));
            };
            return (new TextFormat(f.fontName, size, color, ((f.fontStyle == FontStyle.BOLD) || (f.fontStyle == FontStyle.BOLD_ITALIC)), ((f.fontStyle == FontStyle.ITALIC) || (f.fontStyle == FontStyle.BOLD_ITALIC))));
        }

        public static function cover(_arg_1:TextField):void
        {
            var _local_5:TextFormat;
            var _local_6:int;
            var _local_7:TextFormat;
            if (!embedded())
            {
                return;
            };
            var _local_2:Boolean = Font(faces[0]).hasGlyphs(_arg_1.text.replace(CTRL_RE, ""));
            if (_local_2 == _arg_1.embedFonts)
            {
                return;
            };
            _arg_1.embedFonts = _local_2;
            var _local_3:int = _arg_1.length;
            var _local_4:int;
            while (_local_4 < _local_3)
            {
                _local_5 = _arg_1.getTextFormat(_local_4, (_local_4 + 1));
                _local_6 = (_local_4 + 1);
                while (_local_6 < _local_3)
                {
                    _local_7 = _arg_1.getTextFormat(_local_6, (_local_6 + 1));
                    if ((((!(_local_7.font == _local_5.font)) || (!(_local_7.bold == _local_5.bold))) || (!(_local_7.italic == _local_5.italic)))) break;
                    _local_6++;
                };
                _arg_1.setTextFormat(swapFace(_local_5, _local_2), _local_4, _local_6);
                _local_4 = _local_6;
            };
            _arg_1.defaultTextFormat = swapFace(_arg_1.defaultTextFormat, _local_2);
        }

        public static function embedHtml(html:String):String
        {
            var b:int;
            var it:int;
            var closers:Array;
            if (!embedded())
            {
                return (html);
            };
            b = 0;
            it = 0;
            closers = [];
            return (html.replace(BI_TAG_RE, function (... _args):String
            {
                var _local_2:* = (String(_args[2]).toLowerCase() == "b");
                if (_args[1] == "/")
                {
                    if (_local_2)
                    {
                        if (b > 0)
                        {
                            b--;
                        };
                    }
                    else
                    {
                        if (it > 0)
                        {
                            it--;
                        };
                    };
                    return ((closers.length > 0) ? closers.pop() : "");
                };
                if (_local_2)
                {
                    b++;
                }
                else
                {
                    it++;
                };
                var _local_3:* = faces[(((b > 0) ? 1 : 0) | ((it > 0) ? 2 : 0))];
                var _local_4:* = ((_local_3.fontStyle == FontStyle.BOLD) || (_local_3.fontStyle == FontStyle.BOLD_ITALIC));
                var _local_5:* = ((_local_3.fontStyle == FontStyle.ITALIC) || (_local_3.fontStyle == FontStyle.BOLD_ITALIC));
                closers.push(((((_local_5) ? "</i>" : "") + ((_local_4) ? "</b>" : "")) + "</font>"));
                return (((('<font face="' + _local_3.fontName) + '">') + ((_local_4) ? "<b>" : "")) + ((_local_5) ? "<i>" : ""));
            }));
        }

        private static function swapFace(_arg_1:TextFormat, _arg_2:Boolean):TextFormat
        {
            var _local_7:Font;
            var _local_3:* = (_arg_1.bold == true);
            var _local_4:* = (_arg_1.italic == true);
            var _local_5:int;
            while (_local_5 < 4)
            {
                _local_7 = faces[_local_5];
                if (((_local_7.fontName == _arg_1.font) && (!(_local_7.fontName == "Arial"))))
                {
                    _local_3 = (!((_local_5 & 0x01) == 0));
                    _local_4 = (!((_local_5 & 0x02) == 0));
                    break;
                };
                _local_5++;
            };
            var _local_6:TextFormat = ((_arg_2) ? fmt(12, 0, _local_3, _local_4) : new TextFormat("Arial", null, null, _local_3, _local_4));
            _arg_1.font = _local_6.font;
            _arg_1.bold = _local_6.bold;
            _arg_1.italic = _local_6.italic;
            return (_arg_1);
        }

        public static function tf(_arg_1:int, _arg_2:uint, _arg_3:Boolean=false, _arg_4:Boolean=false):TextField
        {
            var _local_5:TextField = new TextField();
            _local_5.embedFonts = embedded();
            if (_local_5.embedFonts)
            {
                _local_5.antiAliasType = AntiAliasType.ADVANCED;
            };
            _local_5.selectable = false;
            _local_5.mouseEnabled = false;
            _local_5.multiline = false;
            _local_5.wordWrap = false;
            _local_5.autoSize = TextFieldAutoSize.LEFT;
            _local_5.defaultTextFormat = fmt(_arg_1, _arg_2, _arg_3, _arg_4);
            return (_local_5);
        }

        public static function fit(_arg_1:TextField, _arg_2:Number):void
        {
            var _local_7:int;
            if (_arg_1.textWidth <= _arg_2)
            {
                return;
            };
            var _local_3:String = _arg_1.text;
            var _local_4:int;
            var _local_5:int = (_local_3.length - 1);
            var _local_6:int;
            while (_local_4 <= _local_5)
            {
                _local_7 = ((_local_4 + _local_5) >> 1);
                _arg_1.text = (_local_3.substr(0, _local_7) + "…");
                if (_arg_1.textWidth <= _arg_2)
                {
                    _local_6 = _local_7;
                    _local_4 = (_local_7 + 1);
                }
                else
                {
                    _local_5 = (_local_7 - 1);
                };
            };
            _arg_1.text = (_local_3.substr(0, _local_6) + "…");
        }

        public static function envelope(_arg_1:Graphics, _arg_2:Number, _arg_3:Number, _arg_4:Number, _arg_5:Number, _arg_6:Boolean, _arg_7:Boolean):void
        {
            var _local_10:Number;
            var _local_11:Number;
            var _local_12:Number;
            var _local_8:Number = (_arg_2 + (_arg_4 / 2));
            var _local_9:Number = (_arg_3 + (_arg_5 / 2));
            if (_arg_6)
            {
                _arg_1.lineStyle();
                _arg_1.beginFill(16776693);
                _arg_1.drawRect((_arg_2 + (_arg_4 * 0.14)), (_arg_3 - (_arg_5 * 0.3)), (_arg_4 * 0.72), (_arg_5 * 0.3));
                _arg_1.endFill();
            };
            _arg_1.lineStyle(1, 7032366, 1, true);
            _arg_1.beginFill(15983808);
            _arg_1.drawRect(_arg_2, _arg_3, _arg_4, _arg_5);
            _arg_1.endFill();
            _arg_1.lineStyle(1, 9071162, 1, true);
            _arg_1.beginFill(15127202);
            if (_arg_6)
            {
                _arg_1.moveTo(_arg_2, _arg_3);
                _arg_1.lineTo(_local_8, (_arg_3 - (_arg_5 * 0.55)));
                _arg_1.lineTo((_arg_2 + _arg_4), _arg_3);
                _arg_1.lineTo(_arg_2, _arg_3);
            }
            else
            {
                _arg_1.moveTo(_arg_2, _arg_3);
                _arg_1.lineTo(_local_8, _local_9);
                _arg_1.lineTo((_arg_2 + _arg_4), _arg_3);
                _arg_1.lineTo(_arg_2, _arg_3);
            };
            _arg_1.endFill();
            if (_arg_7)
            {
                _local_10 = _local_8;
                _local_11 = ((_arg_6) ? (_arg_3 - (_arg_5 * 0.55)) : _local_9);
                _local_12 = (_arg_5 * 0.18);
                _arg_1.lineStyle(1, 7999504, 1, true);
                _arg_1.beginFill(11674146);
                _arg_1.drawCircle(_local_10, _local_11, _local_12);
                _arg_1.endFill();
            };
        }

        public static function gift(_arg_1:Graphics, _arg_2:Number, _arg_3:Number, _arg_4:Number):void
        {
            var _local_5:Number = (_arg_4 / 2);
            var _local_6:Number = (_arg_2 - _local_5);
            var _local_7:Number = (_arg_3 - _local_5);
            _arg_1.lineStyle(1, 9071162, 1, true);
            _arg_1.beginFill(GOLD);
            _arg_1.drawRect(_local_6, _local_7, _arg_4, _arg_4);
            _arg_1.endFill();
            var _local_8:Number = (_arg_4 * 0.18);
            _arg_1.lineStyle();
            _arg_1.beginFill(12986408);
            _arg_1.drawRect((_arg_2 - (_local_8 / 2)), _local_7, _local_8, _arg_4);
            _arg_1.drawRect(_local_6, (_arg_3 - (_local_8 / 2)), _arg_4, _local_8);
            _arg_1.endFill();
            var _local_9:Number = (_arg_4 * 0.16);
            _arg_1.beginFill(12986408);
            _arg_1.drawCircle((_arg_2 - _local_9), (_local_7 - (_local_9 * 0.3)), _local_9);
            _arg_1.drawCircle((_arg_2 + _local_9), (_local_7 - (_local_9 * 0.3)), _local_9);
            _arg_1.endFill();
        }

        public static function check(_arg_1:Graphics, _arg_2:Number, _arg_3:Number, _arg_4:Number):void
        {
            _arg_1.lineStyle(1, 0xFFFFFF, 1, true);
            _arg_1.beginFill(3055172);
            _arg_1.drawCircle(_arg_2, _arg_3, _arg_4);
            _arg_1.endFill();
            _arg_1.lineStyle(2, 0xFFFFFF, 1, true);
            _arg_1.moveTo((_arg_2 - (_arg_4 * 0.5)), _arg_3);
            _arg_1.lineTo((_arg_2 - (_arg_4 * 0.15)), (_arg_3 + (_arg_4 * 0.4)));
            _arg_1.lineTo((_arg_2 + (_arg_4 * 0.5)), (_arg_3 - (_arg_4 * 0.35)));
        }

        public static function button(_arg_1:String, _arg_2:int, _arg_3:int, _arg_4:String):Sprite
        {
            var _local_5:Sprite = new Sprite();
            _local_5.buttonMode = true;
            _local_5.useHandCursor = true;
            _local_5.mouseChildren = false;
            var _local_6:* = (!(_arg_4 == "plain"));
            var _local_7:int = ((_arg_4 == "plain") ? 12 : ((_arg_3 >= 28) ? 14 : 12));
            var _local_8:uint = ((_arg_4 == "plain") ? 14731680 : 0xFFFFFF);
            var _local_9:TextField = tf(_local_7, _local_8, _local_6);
            _local_9.filters = [new DropShadowFilter(1, 45, 0, 0.6, 2, 2, 1, 1)];
            _local_9.text = _arg_1;
            _local_5.addChild(_local_9);
            var _local_10:Object = {
                "w":_arg_2,
                "h":_arg_3,
                "style":_arg_4,
                "enabled":true,
                "hover":false,
                "tf":_local_9
            };
            buttonState[_local_5] = _local_10;
            drawButton(_local_5, _local_10);
            _local_5.addEventListener(MouseEvent.ROLL_OVER, onButtonOver, false, 0, true);
            _local_5.addEventListener(MouseEvent.ROLL_OUT, onButtonOut, false, 0, true);
            return (_local_5);
        }

        public static function setButton(_arg_1:Sprite, _arg_2:Boolean, _arg_3:String=null):void
        {
            var _local_4:Object = buttonState[_arg_1];
            if (_local_4 == null)
            {
                return;
            };
            _local_4.enabled = _arg_2;
            if (_arg_3 != null)
            {
                TextField(_local_4.tf).text = _arg_3;
            };
            drawButton(_arg_1, _local_4);
        }

        public static function isEnabled(_arg_1:Sprite):Boolean
        {
            var _local_2:Object = buttonState[_arg_1];
            return ((_local_2 == null) ? true : Boolean(_local_2.enabled));
        }

        private static function drawButton(_arg_1:Sprite, _arg_2:Object):void
        {
            var _local_5:int;
            var _local_8:uint;
            var _local_9:uint;
            var _local_3:Graphics = _arg_1.graphics;
            _local_3.clear();
            var _local_4:int = int(_arg_2.w);
            _local_5 = int(_arg_2.h);
            var _local_6:Matrix = new Matrix();
            _local_6.createGradientBox(_local_4, _local_5, (Math.PI / 2), 0, 0);
            var _local_7:TextField = TextField(_arg_2.tf);
            if (!_arg_2.enabled)
            {
                _local_3.lineStyle(1, 0x666666, 1, true);
                _local_3.beginGradientFill(GradientType.LINEAR, [0x555555, 0x333333], [1, 1], [0, 0xFF], _local_6);
                _local_3.drawRoundRect(0, 0, _local_4, _local_5, 12, 12);
                _local_3.endFill();
                _local_7.textColor = 0x999999;
            }
            else
            {
                if (_arg_2.style == "green")
                {
                    _local_8 = ((_arg_2.hover) ? 6081385 : 4830038);
                    _local_9 = ((_arg_2.hover) ? 2593846 : 2062892);
                    _local_3.lineStyle(1, TRIM, 1, true);
                    _local_3.beginGradientFill(GradientType.LINEAR, [_local_8, _local_9], [1, 1], [0, 0xFF], _local_6);
                    _local_3.drawRoundRect(0, 0, _local_4, _local_5, 12, 12);
                    _local_3.endFill();
                    _local_7.textColor = 0xFFFFFF;
                }
                else
                {
                    _local_3.lineStyle(1, 9071162, 1, true);
                    _local_3.beginFill(((_arg_2.hover) ? 4863524 : 3811866));
                    _local_3.drawRect(0, 0, _local_4, _local_5);
                    _local_3.endFill();
                    _local_7.textColor = 14731680;
                };
            };
            _arg_1.buttonMode = Boolean(_arg_2.enabled);
            _local_7.x = Math.round(((_local_4 - _local_7.textWidth) / 2));
            _local_7.y = (Math.round(((_local_5 - _local_7.textHeight) / 2)) - 1);
        }

        private static function onButtonOver(_arg_1:MouseEvent):void
        {
            var _local_2:Sprite;
            var _local_3:Object;
            try
            {
                _local_2 = (_arg_1.currentTarget as Sprite);
                _local_3 = buttonState[_local_2];
                if (((_local_3 == null) || (_local_3.hover)))
                {
                    return;
                };
                _local_3.hover = true;
                drawButton(_local_2, _local_3);
            }
            catch(err:Error)
            {
            };
        }

        private static function onButtonOut(_arg_1:MouseEvent):void
        {
            var _local_2:Sprite;
            var _local_3:Object;
            try
            {
                _local_2 = (_arg_1.currentTarget as Sprite);
                _local_3 = buttonState[_local_2];
                if (((_local_3 == null) || (!(_local_3.hover))))
                {
                    return;
                };
                _local_3.hover = false;
                drawButton(_local_2, _local_3);
            }
            catch(err:Error)
            {
            };
        }

        public static function commas(_arg_1:Number):String
        {
            var _local_2:* = (_arg_1 < 0);
            var _local_3:String = String(int(Math.abs(_arg_1)));
            var _local_4:* = "";
            var _local_5:int;
            var _local_6:int = (_local_3.length - 1);
            while (_local_6 >= 0)
            {
                _local_4 = (_local_3.charAt(_local_6) + _local_4);
                if ((((++_local_5 % 3) == 0) && (!(_local_6 == 0))))
                {
                    _local_4 = ("," + _local_4);
                };
                _local_6--;
            };
            return (((_local_2) ? "-" : "") + _local_4);
        }

        public static function shortNum(_arg_1:Number):String
        {
            var _local_5:String;
            var _local_2:Number = Number(_arg_1);
            var _local_3:* = (_local_2 < 0);
            var _local_4:Number = Math.abs(_local_2);
            if (_local_4 < 10000)
            {
                return (commas(_local_2));
            };
            if (_local_4 < 1000000)
            {
                _local_5 = (fmtDec((_local_4 / 1000)) + "K");
            }
            else
            {
                _local_5 = (fmtDec((_local_4 / 1000000)) + "M");
            };
            return (((_local_3) ? "-" : "") + _local_5);
        }

        private static function fmtDec(_arg_1:Number):String
        {
            var _local_2:Number = (Math.floor((_arg_1 * 10)) / 10);
            var _local_3:String = _local_2.toFixed(1);
            if (_local_3.substr((_local_3.length - 2)) == ".0")
            {
                _local_3 = _local_3.substr(0, (_local_3.length - 2));
            };
            return (_local_3);
        }

        private static function sameDay(_arg_1:Date, _arg_2:Date):Boolean
        {
            return (((_arg_1.fullYear == _arg_2.fullYear) && (_arg_1.month == _arg_2.month)) && (_arg_1.date == _arg_2.date));
        }

        public static function dateShort(_arg_1:Number):String
        {
            var _local_2:Date = new Date(((Number(_arg_1) * 1000) + serverOffsetMs));
            var _local_3:Date = new Date((new Date().time + serverOffsetMs));
            if (sameDay(_local_2, _local_3))
            {
                return ("Today");
            };
            var _local_4:Date = new Date((_local_3.time - 86400000));
            if (sameDay(_local_2, _local_4))
            {
                return ("Yesterday");
            };
            return ((MONTHS[_local_2.month] + " ") + _local_2.date);
        }

        public static function dateLong(_arg_1:Number):String
        {
            var _local_2:Date = new Date(((Number(_arg_1) * 1000) + serverOffsetMs));
            var _local_3:int = (_local_2.hours % 12);
            var _local_4:int = _local_2.minutes;
            return ((((((((((MONTHS_LONG[_local_2.month] + " ") + _local_2.date) + ", ") + _local_2.fullYear) + " · ") + ((_local_3 == 0) ? 12 : _local_3)) + ":") + ((_local_4 < 10) ? "0" : "")) + _local_4) + ((_local_2.hours < 12) ? " AM" : " PM"));
        }

        public static function expiryText(_arg_1:Number):String
        {
            var _local_2:Number = (Number(_arg_1) - (new Date().time / 1000));
            if (_local_2 >= 172800)
            {
                return (("Expires in " + Math.floor((_local_2 / 86400))) + " days");
            };
            if (_local_2 >= 86400)
            {
                return ("Expires in 1 day");
            };
            if (_local_2 >= 7200)
            {
                return (("Expires in " + Math.floor((_local_2 / 3600))) + " hours");
            };
            if (_local_2 > 0)
            {
                return ("Expires soon");
            };
            return ("Expired");
        }

        public static function soon(_arg_1:Number):Boolean
        {
            var _local_2:Number = (Number(_arg_1) - (new Date().time / 1000));
            return (_local_2 < 259200);
        }

        private static function pushText(_arg_1:Array, _arg_2:String):void
        {
            if (((_arg_2 == null) || (_arg_2.length == 0)))
            {
                return;
            };
            var _local_3:String = trimBr(convertText(_arg_2));
            if (_local_3.length > 0)
            {
                _arg_1.push({
                    "t":"text",
                    "html":_local_3
                });
            };
        }

        private static function trimBr(_arg_1:String):String
        {
            var _local_2:String = _arg_1;
            while (((_local_2.length >= 4) && (_local_2.substr(0, 4).toLowerCase() == "<br>")))
            {
                _local_2 = _local_2.substr(4);
            };
            while (((_local_2.length >= 4) && (_local_2.substr((_local_2.length - 4)).toLowerCase() == "<br>")))
            {
                _local_2 = _local_2.substr(0, (_local_2.length - 4));
            };
            return (_local_2);
        }

        private static function convertText(_arg_1:String):String
        {
            var _local_2:String = _arg_1;
            _local_2 = _local_2.split("&").join("&amp;");
            _local_2 = _local_2.split("<").join("&lt;");
            _local_2 = _local_2.split(">").join("&gt;");
            _local_2 = _local_2.split('"').join("&quot;");
            _local_2 = _local_2.split("\r\n").join("<br>");
            _local_2 = _local_2.split("\n").join("<br>");
            _local_2 = _local_2.replace(/\[b\]/gi, "<b>");
            _local_2 = _local_2.replace(/\[\/b\]/gi, "</b>");
            _local_2 = _local_2.replace(/\[i\]/gi, "<i>");
            _local_2 = _local_2.replace(/\[\/i\]/gi, "</i>");
            _local_2 = _local_2.replace(/\[u\]/gi, "<u>");
            _local_2 = _local_2.replace(/\[\/u\]/gi, "</u>");
            _local_2 = _local_2.replace(/\[color=#([0-9a-fA-F]{6})\]/gi, '<font color="#$1">');
            _local_2 = _local_2.replace(/\[color=[^\]]*\]/gi, "");
            _local_2 = _local_2.replace(/\[\/color\]/gi, "</font>");
            _local_2 = _local_2.replace(/\[size=(\d+)\]/gi, sizeReplacer);
            _local_2 = _local_2.replace(/\[size=[^\]]*\]/gi, "");
            _local_2 = _local_2.replace(/\[\/size\]/gi, "</font>");
            _local_2 = _local_2.replace(/\[center\]/gi, '<p align="center">');
            _local_2 = _local_2.replace(/\[\/center\]/gi, "</p>");
            return (_local_2.replace(/\[url=([^\]]*)\](.*?)\[\/url\]/gi, urlReplacer));
        }

        private static function sizeReplacer(_arg_1:String, _arg_2:String, _arg_3:int, _arg_4:String):String
        {
            var _local_5:int = int(_arg_2);
            if (_local_5 < 9)
            {
                _local_5 = 9;
            };
            if (_local_5 > 24)
            {
                _local_5 = 24;
            };
            return (('<font size="' + _local_5) + '">');
        }

        private static function urlReplacer(_arg_1:String, _arg_2:String, _arg_3:String, _arg_4:int, _arg_5:String):String
        {
            if (((((/^https?:\/\//i.test(_arg_2)) && (_arg_2.indexOf('"') < 0)) && (_arg_2.indexOf("'") < 0)) && (_arg_2.indexOf("[") < 0)))
            {
                return (((('<a href="event:' + _arg_2) + '"><u><font color="#1A4F8B">') + _arg_3) + "</font></u></a>");
            };
            return (_arg_3);
        }

        public static function bbBlocks(_arg_1:String):Array
        {
            var _local_7:String;
            var _local_8:String;
            var _local_2:Array = [];
            if (((_arg_1 == null) || (_arg_1.length == 0)))
            {
                return (_local_2);
            };
            if (HTML_TAG_RE.test(_arg_1))
            {
                return (htmlBlocks(_arg_1));
            };
            var _local_3:RegExp = /\[img\](.*?)\[\/img\]|\[img=([^\]]*)\]/gi;
            var _local_4:int;
            var _local_5:int;
            var _local_6:Object = _local_3.exec(_arg_1);
            while (_local_6 != null)
            {
                _local_7 = _arg_1.substring(_local_5, _local_6.index);
                _local_5 = _local_3.lastIndex;
                _local_8 = ((_local_6[1] != null) ? _local_6[1] : _local_6[2]);
                if ((((!(_local_8 == null)) && (_local_4 < 5)) && (IMG_URL_RE.test(_local_8))))
                {
                    pushText(_local_2, _local_7);
                    _local_2.push({
                        "t":"img",
                        "url":_local_8
                    });
                    _local_4++;
                }
                else
                {
                    pushText(_local_2, _local_7);
                };
                _local_6 = _local_3.exec(_arg_1);
            };
            pushText(_local_2, _arg_1.substring(_local_5));
            return (_local_2);
        }

        public static function htmlBlocks(body:String):Array
        {
            var re:RegExp;
            var skipTag:String;
            var skipDepth:int;
            var m:Object;
            var tok:String;
            var name:String;
            var closing:Boolean;
            hbOut = [];
            hbBuf = "";
            hbStack = [];
            hbEdge = true;
            hbImgs = 0;
            try
            {
                re = /<!--[\s\S]*?-->|<(\/?)([a-zA-Z][a-zA-Z0-9]*)((?:"[^"]*"|'[^']*'|[^>"'])*)>|<[^>]*>|[^<]+|</g;
                skipTag = null;
                skipDepth = 0;
                while ((m = re.exec(body)) != null)
                {
                    tok = String(m[0]);
                    name = ((m[2] != null) ? String(m[2]).toLowerCase() : "");
                    closing = ((!(m[1] == null)) && (String(m[1]).length > 0));
                    if (skipTag != null)
                    {
                        if (name == skipTag)
                        {
                            if (closing)
                            {
                                skipDepth = (skipDepth - 1);
                                if (skipDepth <= 0)
                                {
                                    skipTag = null;
                                };
                            }
                            else
                            {
                                skipDepth = (skipDepth + 1);
                            };
                        };
                    }
                    else
                    {
                        if (name.length == 0)
                        {
                            if (((tok == "<") || (!(tok.charAt(0) == "<"))))
                            {
                                hbText(tok);
                            };
                        }
                        else
                        {
                            if (closing)
                            {
                                hbClose(name);
                            }
                            else
                            {
                                if (HB_DROP[name] != null)
                                {
                                    if (tok.substr((tok.length - 2)) != "/>")
                                    {
                                        skipTag = name;
                                        skipDepth = 1;
                                    };
                                }
                                else
                                {
                                    hbOpen(name, String(m[3]));
                                };
                            };
                        };
                    };
                };
                hbPushBlock();
            }
            catch(e:Error)
            {
                hbOut = [];
                pushText(hbOut, decodeEntities(body.replace(/<[^>]*>/g, "")));
            };
            var result:Array = hbOut;
            hbOut = null;
            hbStack = null;
            return (result);
        }

        private static function hbPush(_arg_1:String, _arg_2:String, _arg_3:String, _arg_4:String=null):Object
        {
            if (hbStack.length >= 32)
            {
                return (null);
            };
            hbBuf = (hbBuf + _arg_2);
            var _local_5:Object = {
                "tag":_arg_1,
                "close":_arg_3,
                "reopen":((_arg_4 == null) ? _arg_2 : _arg_4),
                "start":hbBuf.length,
                "cnt":{}
            };
            hbStack.push(_local_5);
            return (_local_5);
        }

        private static function hbPushBlock():void
        {
            var _local_3:int;
            var _local_4:Object;
            var _local_1:String = hbBuf;
            var _local_2:* = "";
            _local_3 = (hbStack.length - 1);
            while (_local_3 >= 0)
            {
                _local_1 = (_local_1 + hbStack[_local_3].close);
                _local_3--;
            };
            _local_3 = 0;
            while (_local_3 < hbStack.length)
            {
                _local_4 = hbStack[_local_3];
                _local_2 = (_local_2 + _local_4.reopen);
                if (_local_4.tag == "li")
                {
                    _local_4.close = "";
                    _local_4.reopen = "";
                };
                _local_3++;
            };
            hbBuf = _local_2;
            hbEdge = true;
            _local_1 = _local_1.replace(/^(?:<br>|<p[^>]*><\/p>)+/i, "").replace(/(?:<br>|<p[^>]*><\/p>)+$/i, "");
            if (/[^\s ]/.test(_local_1.replace(/<[^>]*>/g, "")))
            {
                hbOut.push({
                    "t":"text",
                    "html":_local_1
                });
            };
        }

        private static function hbText(_arg_1:String):void
        {
            var _local_2:String = decodeEntities(_arg_1);
            var _local_3:Boolean = hbInStack("pre");
            if (_local_3)
            {
                _local_2 = _local_2.replace(/\r\n|\r/g, "\n");
            }
            else
            {
                _local_2 = _local_2.replace(/[ \t\r\n\f]+/g, " ");
                if (hbEdge)
                {
                    _local_2 = _local_2.replace(/^ +/, "");
                };
            };
            if (_local_2.length == 0)
            {
                return;
            };
            var _local_4:String = esc(_local_2);
            if (_local_3)
            {
                _local_4 = _local_4.split("\n").join("<br>");
            };
            hbBuf = (hbBuf + _local_4);
            hbEdge = false;
        }

        private static function hbInStack(_arg_1:String):Boolean
        {
            var _local_2:int = (hbStack.length - 1);
            while (_local_2 >= 0)
            {
                if (hbStack[_local_2].tag == _arg_1)
                {
                    return (true);
                };
                _local_2--;
            };
            return (false);
        }

        private static function hbClose(_arg_1:String):void
        {
            var _local_3:int;
            var _local_4:Object;
            var _local_2:int = -1;
            _local_3 = (hbStack.length - 1);
            while (_local_3 >= 0)
            {
                if (hbStack[_local_3].tag == _arg_1)
                {
                    _local_2 = _local_3;
                    break;
                };
                _local_3--;
            };
            if (_local_2 < 0)
            {
                return;
            };
            while (hbStack.length > _local_2)
            {
                _local_4 = hbStack.pop();
                if ((((_local_4.tag == "p") || (_local_4.tag == "div")) && (hbBuf.substr(_local_4.start) == "<br>")))
                {
                    hbBuf = hbBuf.substr(0, _local_4.start);
                };
                hbBuf = (hbBuf + _local_4.close);
                if (HB_BLOCK[_local_4.tag] != null)
                {
                    hbEdge = true;
                };
            };
        }

        private static function hbOpen(_arg_1:String, _arg_2:String):void
        {
            var _local_5:int;
            var _local_6:String;
            var _local_7:String;
            var _local_8:Object;
            var _local_10:String;
            var _local_11:String;
            var _local_3:String = attr(_arg_2, "class");
            var _local_4:String = attr(_arg_2, "style");
            var _local_9:Object = ((hbStack.length > 0) ? hbStack[(hbStack.length - 1)] : null);
            if (_arg_1 == "br")
            {
                hbBuf = (hbBuf + "<br>");
                hbEdge = true;
                return;
            };
            if (_arg_1 == "img")
            {
                _local_10 = attr(_arg_2, "src");
                if (((hbImgs < 5) && (IMG_URL_RE.test(_local_10))))
                {
                    hbPushBlock();
                    hbOut.push({
                        "t":"img",
                        "url":_local_10
                    });
                    hbImgs++;
                };
                return;
            };
            if (HB_VOID[_arg_1] != null)
            {
                return;
            };
            if (((((_arg_1 == "p") || (_arg_1 == "li")) && (!(_local_9 == null))) && (_local_9.tag == _arg_1)))
            {
                hbClose(_arg_1);
            };
            switch (_arg_1)
            {
                case "p":
                case "div":
                    _local_5 = indentOf(_local_3);
                    _local_6 = (((((_local_5 > 0) ? tfOpen(_local_5) : "") + "<p") + alignAttr(_local_3, _local_4)) + ">");
                    _local_7 = ("</p>" + ((_local_5 > 0) ? "</textformat>" : ""));
                    break;
                case "h1":
                case "h2":
                case "h3":
                case "h4":
                case "h5":
                case "h6":
                    _local_5 = indentOf(_local_3);
                    _local_6 = (((((((_local_5 > 0) ? tfOpen(_local_5) : "") + "<p") + alignAttr(_local_3, _local_4)) + '><font size="') + HB_SIZES[(int(_arg_1.charAt(1)) - 1)]) + '"><b>');
                    _local_7 = ("</b></font></p>" + ((_local_5 > 0) ? "</textformat>" : ""));
                    break;
                case "strong":
                case "b":
                    _local_6 = "<b>";
                    _local_7 = "</b>";
                    break;
                case "em":
                case "i":
                    _local_6 = "<i>";
                    _local_7 = "</i>";
                    break;
                case "u":
                    _local_6 = "<u>";
                    _local_7 = "</u>";
                    break;
                case "span":
                    _local_6 = fontOpen(_local_3, _local_4);
                    _local_7 = ((_local_6.length > 0) ? "</font>" : "");
                    break;
                case "ul":
                case "ol":
                    if ((((!(_local_9 == null)) && (_local_9.tag == "li")) && (_local_9.close.length > 0)))
                    {
                        hbBuf = (hbBuf + _local_9.close);
                        _local_9.close = "";
                    };
                    _local_6 = "";
                    _local_7 = "";
                    break;
                case "li":
                    _local_6 = liOpen(_arg_2, _local_3);
                    _local_7 = ((_local_6.indexOf("<li>") >= 0) ? "</li>" : "</p></textformat>");
                    if (_local_6.indexOf("<textformat blockindent") == 0)
                    {
                        _local_7 = (_local_7 + "</textformat>");
                    };
                    break;
                case "blockquote":
                    _local_6 = '<textformat blockindent="14"><p><font color="#6B4E2E"><i>';
                    _local_7 = "</i></font></p></textformat>";
                    break;
                case "pre":
                    _local_6 = '<p><font face="_typewriter">';
                    _local_7 = "</font></p>";
                    break;
                case "code":
                    _local_6 = '<font face="_typewriter">';
                    _local_7 = "</font>";
                    break;
                case "a":
                    _local_11 = attr(_arg_2, "href");
                    if (/^https?:\/\/[^\s"'<>\[\]]+$/i.test(_local_11))
                    {
                        _local_6 = (('<a href="event:' + _local_11.split("&").join("&amp;")) + '"><u><font color="#1A4F8B">');
                        _local_7 = "</font></u></a>";
                    }
                    else
                    {
                        _local_6 = "";
                        _local_7 = "";
                    };
                    break;
                default:
                    _local_6 = "";
                    _local_7 = "";
            };
            _local_8 = hbPush(_arg_1, _local_6, _local_7, ((_arg_1 == "li") ? "" : null));
            if (((!(_local_8 == null)) && (!(HB_BLOCK[_arg_1] == null))))
            {
                hbEdge = true;
            };
        }

        private static function liOpen(_arg_1:String, _arg_2:String):String
        {
            var _local_5:int;
            var _local_10:String;
            var _local_3:Object;
            var _local_4:int;
            _local_5 = (hbStack.length - 1);
            while (_local_5 >= 0)
            {
                _local_10 = hbStack[_local_5].tag;
                if (((_local_10 == "ul") || (_local_10 == "ol")))
                {
                    if (_local_3 == null)
                    {
                        _local_3 = hbStack[_local_5];
                    };
                    _local_4++;
                };
                _local_5--;
            };
            var _local_6:String = attr(_arg_1, "data-list").toLowerCase();
            var _local_7:Boolean = ((_local_6.length > 0) ? (_local_6 == "ordered") : ((!(_local_3 == null)) && (_local_3.tag == "ol")));
            var _local_8:int = (indentOf(_arg_2) + ((_local_4 > 1) ? (_local_4 - 1) : 0));
            if (_local_8 > 8)
            {
                _local_8 = 8;
            };
            var _local_9:Object = ((_local_3 != null) ? _local_3.cnt : {});
            if (_local_7)
            {
                _local_9[_local_8] = (int(_local_9[_local_8]) + 1);
            }
            else
            {
                _local_9[_local_8] = 0;
            };
            _local_5 = (_local_8 + 1);
            while (_local_5 <= 8)
            {
                _local_9[_local_5] = 0;
                _local_5++;
            };
            if (_local_7)
            {
                return (((('<textformat leftmargin="' + ((20 * _local_8) + 18)) + '" indent="-18"><p>') + _local_9[_local_8]) + ". ");
            };
            return (((_local_8 > 0) ? tfOpen(_local_8) : "") + "<li>");
        }

        private static function tfOpen(_arg_1:int):String
        {
            return (('<textformat blockindent="' + (20 * _arg_1)) + '">');
        }

        private static function indentOf(_arg_1:String):int
        {
            var _local_2:Object = /ql-indent-(\d+)/.exec(_arg_1);
            if (_local_2 == null)
            {
                return (0);
            };
            var _local_3:int = int(_local_2[1]);
            return ((_local_3 > 8) ? 8 : _local_3);
        }

        private static function alignAttr(_arg_1:String, _arg_2:String):String
        {
            var _local_3:Object = /ql-align-(center|right|justify)/.exec(_arg_1);
            if (_local_3 == null)
            {
                _local_3 = /text-align\s*:\s*(center|right|justify|left)/i.exec(_arg_2);
            };
            if (_local_3 == null)
            {
                return ("");
            };
            return ((' align="' + String(_local_3[1]).toLowerCase()) + '"');
        }

        private static function fontOpen(_arg_1:String, _arg_2:String):String
        {
            var _local_3:* = "";
            var _local_4:int;
            var _local_5:Object = /(?:^|;)\s*color\s*:\s*([^;]+)/i.exec(_arg_2);
            if (_local_5 != null)
            {
                _local_3 = colorOf(String(_local_5[1]));
            };
            _local_5 = /font-size\s*:\s*(\d+(?:\.\d+)?)px/i.exec(_arg_2);
            if (_local_5 != null)
            {
                _local_4 = Math.round(Number(_local_5[1]));
            }
            else
            {
                if (/ql-size-small/.test(_arg_1))
                {
                    _local_4 = 10;
                }
                else
                {
                    if (/ql-size-large/.test(_arg_1))
                    {
                        _local_4 = 18;
                    }
                    else
                    {
                        if (/ql-size-huge/.test(_arg_1))
                        {
                            _local_4 = 24;
                        };
                    };
                };
            };
            if (_local_4 > 0)
            {
                _local_4 = Math.max(9, Math.min(28, _local_4));
            };
            if (((_local_3.length == 0) && (_local_4 == 0)))
            {
                return ("");
            };
            return ((("<font" + ((_local_3.length > 0) ? ((' color="' + _local_3) + '"') : "")) + ((_local_4 > 0) ? ((' size="' + _local_4) + '"') : "")) + ">");
        }

        private static function colorOf(_arg_1:String):String
        {
            var _local_2:String = _arg_1.replace(/^\s+|\s+$/g, "");
            var _local_3:Object = /^#([0-9a-f]{6})$/i.exec(_local_2);
            if (_local_3 != null)
            {
                return ("#" + String(_local_3[1]).toUpperCase());
            };
            _local_3 = /^#([0-9a-f])([0-9a-f])([0-9a-f])$/i.exec(_local_2);
            if (_local_3 != null)
            {
                return ((((((("#" + _local_3[1]) + _local_3[1]) + _local_3[2]) + _local_3[2]) + _local_3[3]) + _local_3[3]).toUpperCase());
            };
            _local_3 = /^rgba?\(\s*(\d{1,3})[\s,]+(\d{1,3})[\s,]+(\d{1,3})/i.exec(_local_2);
            if (_local_3 != null)
            {
                return ((("#" + hex2(int(_local_3[1]))) + hex2(int(_local_3[2]))) + hex2(int(_local_3[3])));
            };
            return ("");
        }

        private static function hex2(_arg_1:int):String
        {
            var _local_2:int = Math.max(0, Math.min(0xFF, _arg_1));
            var _local_3:String = _local_2.toString(16).toUpperCase();
            return ((_local_3.length < 2) ? ("0" + _local_3) : _local_3);
        }

        private static function attr(_arg_1:String, _arg_2:String):String
        {
            var _local_3:Object = new RegExp((("(?:^|\\s)" + _arg_2) + "\\s*=\\s*(?:\"([^\"]*)\"|'([^']*)'|([^\\s\"'>]+))"), "i").exec(_arg_1);
            if (_local_3 == null)
            {
                return ("");
            };
            return (decodeEntities(String(((((_local_3[1]) || (_local_3[2])) || (_local_3[3])) || ("")))));
        }

        private static function esc(_arg_1:String):String
        {
            return (_arg_1.split("&").join("&amp;").split("<").join("&lt;").split(">").join("&gt;").split('"').join("&quot;"));
        }

        private static function decodeEntities(_arg_1:String):String
        {
            return (_arg_1.replace(/&(#x[0-9a-fA-F]+|#[0-9]+|[a-zA-Z]+);/g, entityReplacer));
        }

        private static function entityReplacer(_arg_1:String, _arg_2:String, _arg_3:int, _arg_4:String):String
        {
            var _local_5:Number = -1;
            if (_arg_2.charAt(0) == "#")
            {
                _local_5 = ((_arg_2.charAt(1).toLowerCase() == "x") ? parseInt(_arg_2.substr(2), 16) : parseInt(_arg_2.substr(1), 10));
            }
            else
            {
                switch (_arg_2.toLowerCase())
                {
                    case "amp":
                        _local_5 = 38;
                        break;
                    case "lt":
                        _local_5 = 60;
                        break;
                    case "gt":
                        _local_5 = 62;
                        break;
                    case "quot":
                        _local_5 = 34;
                        break;
                    case "apos":
                        _local_5 = 39;
                        break;
                    case "nbsp":
                        _local_5 = 160;
                        break;
                    default:
                        return (_arg_1);
                };
            };
            if ((((isNaN(_local_5)) || (_local_5 > 0xFFFF)) || ((_local_5 >= 0xD800) && (_local_5 <= 57343))))
            {
                return ("");
            };
            if (_local_5 < 32)
            {
                return (" ");
            };
            return (String.fromCharCode(_local_5));
        }

        public static function itemLinkage(o:Object):String
        {
            var t:String;
            var s:String = "";
            try
            {
                t = String(o.sType).toLowerCase();
                if (((t == "serveruse") || (t == "clientuse")))
                {
                    s = (((!(o.sFile == null)) && (String(o.sFile).length > 0)) ? String(o.sFile) : String(o.sIcon));
                }
                else
                {
                    if ((((o.sIcon == null) || (o.sIcon == "")) || (o.sIcon == "none")))
                    {
                        s = (((!(o.sLink == null)) && (!(String(o.sLink).toLowerCase() == "none"))) ? "iidesign" : "iibag");
                    }
                    else
                    {
                        s = String(o.sIcon);
                    };
                };
            }
            catch(e:Error)
            {
                s = "";
            };
            return (s);
        }

        public static function icon(rootClass:MovieClip, link:String):DisplayObject
        {
            var c:Class;
            var d:DisplayObject;
            var mc:MovieClip;
            if (((link == null) || (link.length == 0)))
            {
                return (null);
            };
            try
            {
                c = (iconClassCache[link] as Class);
                if (c == null)
                {
                    try
                    {
                        c = (getDefinitionByName(link) as Class);
                    }
                    catch(e1:Error)
                    {
                        c = null;
                    };
                    if ((((c == null) && (!(rootClass == null))) && (!(rootClass.world == null))))
                    {
                        try
                        {
                            c = (rootClass.world.getClass(link) as Class);
                        }
                        catch(e2:Error)
                        {
                            c = null;
                        };
                    };
                    if (c != null)
                    {
                        iconClassCache[link] = c;
                    };
                };
                if (c == null)
                {
                    return (null);
                };
                d = (new (c)() as DisplayObject);
                if (d == null)
                {
                    return (null);
                };
                if ((d is MovieClip))
                {
                    mc = MovieClip(d);
                    mc.gotoAndStop(1);
                    mc.mouseEnabled = false;
                    mc.mouseChildren = false;
                };
                return (d);
            }
            catch(e:Error)
            {
                return (null);
            };
        }


    }
}//package liteAssets.draw

