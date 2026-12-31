// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//org.sepy.ColorPicker.ColorPicker2

package org.sepy.ColorPicker
{
    import flash.display.MovieClip;
    import flash.geom.ColorTransform;
    import flash.events.MouseEvent;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import flash.text.*;
    import fl.motion.*;

    public class ColorPicker2 extends MovieClip 
    {

        private static var ADV_PANEL_DEPTH:Number = 5;
        public static var version:String = "2.2";
        public static var DOWN_LEFT:String = "DL";
        public static var DOWN_RIGHT:String = "DR";
        public static var UP_LEFT:String = "UL";
        public static var UP_RIGHT:String = "UR";
        private static var MIN_WIDTH:Number = 130;

        public var cpicker:MovieClip;
        private var _colors:Array = [];
        private var _opening_color:Number;
        private var _color:Number;
        private var _direction:String;
        private var _columns:Number = 21;
        private var panel:MovieClip;
        private var _baseColors:Array;
        private var selectedColorMC:MovieClip;
        public var _opened:Boolean;
        private var _allowUserColor:Boolean;
        private var keyListener:Object;
        private var advancedColor:MovieClip;
        private var noColor:MovieClip;
        public var advancedColorPanel:MovieClip;
        private var _useAdvColors:Boolean;
        private var _useNoColor:Boolean;
        private var newMC:MovieClip;
        private var newClass:*;
        private var hover:Boolean = false;
        private var hoverColor:uint;
        public var m_fillType:String = "linear";
        public var m_colors:Array = [0xFF0000, 0xFFFF00, 0xFF00, 0xFFFF, 0xFF, 0xFF00FF, 0xFF0000];
        public var m_alphas:Array = [100, 100, 100, 100, 100, 100, 100];
        public var m_ratios:Array = [0, 42, 64, 127, 184, 215, 0xFF];
        public var m_matrix:Object = {
            "matrixType":"box",
            "x":0,
            "y":0,
            "w":175,
            "h":187,
            "r":0
        };

        public function ColorPicker2()
        {
            addFrameScript(0, this.frame1);
            this._color = 0;
            this._allowUserColor = true;
            this._baseColors = [0xFF00FF, 0xFFFF, 0xFFFF00, 0xFF, 0xFF00, 0xFF0000, 0xFFFFFF, 0xCCCCCC, 0x999999, 0x666666, 0x333333, 0];
            this._colors = this.getStandardColors();
            this.initComponent();
        }

        public static function ColorToString(_arg_1:Number):String
        {
            var _local_2:String = Math.abs(_arg_1).toString(16);
            while (_local_2.length < 6)
            {
                _local_2 = ("0" + _local_2);
            };
            return (_local_2.toUpperCase());
        }

        public static function StringToColor(_arg_1:String):Number
        {
            return (parseInt(_arg_1, 16));
        }

        public static function ColorToRGB(_arg_1:Number):Object
        {
            var _local_2:Object = new Object();
            _local_2.red = ((_arg_1 >> 16) & 0xFF);
            _local_2.green = ((_arg_1 >> 8) & 0xFF);
            _local_2.blue = (_arg_1 & 0xFF);
            return (_local_2);
        }


        private function initComponent():void
        {
            this.useHandCursor = false;
            this.cpicker.nocolor_face.visible = false;
            this.cpicker.addEventListener(MouseEvent.CLICK, this.openMC, false, 0, true);
        }

        public function setIsOpened(_arg_1:Boolean):void
        {
            if (((_arg_1) && (!(this._opened))))
            {
                this._opening_color = this._color;
                this.attachPanel();
                this._opened = true;
            }
            else
            {
                if (this.panel != null)
                {
                    this.removeChild(this.panel);
                    this.panel = null;
                    stage.removeEventListener(MouseEvent.CLICK, this.onClickOutside, false);
                };
                if (this.advancedColorPanel != null)
                {
                    this.removeChild(this.advancedColorPanel);
                    this.advancedColorPanel = null;
                };
                this._opened = false;
            };
        }

        public function getIsOpened():Boolean
        {
            return ((this._opened) || (!(this.advancedColorPanel == null)));
        }

        private function colorMC(_arg_1:MovieClip, _arg_2:uint):void
        {
            var _local_3:* = ColorToRGB(_arg_2);
            _arg_1.transform.colorTransform = new ColorTransform(1, 1, 1, 1, _local_3.red, _local_3.green, _local_3.blue, 0);
        }

        private function attachPanel():void
        {
            this.panel = new MovieClip();
            this.panel.name = "panel";
            this.newMC = new MovieClip();
            this.newMC.name = "backgrounds";
            this.panel.addChild(this.newMC);
            this.newMC = new MovieClip();
            this.newMC.name = "colors";
            this.panel.colors = this.panel.addChild(this.newMC);
            this.newMC.x = 3;
            this.newMC.y = 26;
            this.newMC.addEventListener(MouseEvent.ROLL_OUT, this.onRollOutColors, false, 0, true);
            this.populateColorPanel();
            var _local_1:Number = ((((this.newMC.width < ColorPicker2.MIN_WIDTH) ? ColorPicker2.MIN_WIDTH : this.newMC.width) + 6) + this.newMC.x);
            var _local_2:Number = ((this.newMC.height + 6) + this.newMC.y);
            var _local_3:MovieClip = (this.panel.getChildByName("backgrounds") as MovieClip);
            _local_3.graphics.lineStyle(1, 0xFFFFFF, 100);
            _local_3.graphics.beginFill(13947080, 100);
            _local_3.graphics.moveTo(0, 0);
            _local_3.graphics.lineTo(_local_1, 0);
            _local_3.graphics.lineStyle(1, 0x808080, 100);
            _local_3.graphics.lineTo(_local_1, _local_2);
            _local_3.graphics.lineTo(0, _local_2);
            _local_3.graphics.lineStyle(1, 0xFFFFFF, 100);
            _local_3.graphics.lineTo(0, 0);
            _local_3.graphics.endFill();
            _local_3.graphics.lineStyle(1, 0, 100);
            _local_3.graphics.moveTo((_local_1 + 1), 0);
            _local_3.graphics.lineTo((_local_1 + 1), (_local_2 + 1));
            _local_3.graphics.lineTo(0, (_local_2 + 1));
            this.newMC = (new ColorDisplay() as MovieClip);
            this.newMC.name = "color_display";
            this.panel.addChild(this.newMC);
            this.newMC.color = this.selectedColor;
            this.colorMC(this.newMC, this.selectedColor);
            this.newMC.x = 3;
            this.newMC.y = 3;
            this.newMC.addEventListener(MouseEvent.CLICK, this.onClicks, false, 0, true);
            this.newMC = new ColorInput();
            this.newMC.name = "color_input";
            this.panel.addChildAt(this.newMC, 1);
            this.newMC.color = this.selectedColor;
            this.newMC.x = 48;
            this.newMC.y = 3;
            var _local_4:MovieClip = (this.panel.getChildByName("colors") as MovieClip);
            this.newMC = new face_borders();
            this.newMC.name = "face_borders";
            var _local_5:ColorTransform = this.newMC.transform.colorTransform;
            _local_5.color = 0xFFFFFF;
            this.newMC.transform.colorTransform = _local_5;
            _local_4.face_borders = _local_4.addChild(this.newMC);
            if (this.selectedColorMC == null)
            {
                this.newMC.visible = false;
            }
            else
            {
                this.newMC.x = this.selectedColorMC.x;
                this.newMC.y = this.selectedColorMC.y;
            };
            switch (this.direction)
            {
                case ColorPicker2.DOWN_LEFT:
                    this.panel.x = ((this.cpicker.x - this.panel.width) + this.cpicker.width);
                    this.panel.y = ((this.cpicker.y + this.cpicker.height) + 5);
                    break;
                case ColorPicker2.UP_LEFT:
                    this.panel.x = ((this.cpicker.x - this.panel.width) + this.cpicker.width);
                    this.panel.y = ((this.cpicker.y - this.panel.height) - 5);
                    break;
                case ColorPicker2.UP_RIGHT:
                    this.panel.x = this.cpicker.x;
                    this.panel.y = ((this.cpicker.y - this.panel.height) - 5);
                    break;
                default:
                    this.panel.x = this.cpicker.x;
                    this.panel.y = ((this.cpicker.y + this.cpicker.height) + 5);
            };
            if (this.useNoColorSelector)
            {
                this.noColor = (new NoColorButton() as MovieClip);
                this.noColor.name = "NoColorButton";
                this.panel.addChild(this.noColor);
                this.noColor.x = ((this.panel.width - this.noColor.width) - 7);
                this.noColor.y = 3;
            };
            if (this.useAdvancedColorSelector)
            {
                this.advancedColor = (new AdvancedColorButton() as MovieClip);
                this.advancedColor.name = "advancedColor";
                this.panel.addChild(this.advancedColor);
                this.advancedColor.x = ((this.panel.width - this.advancedColor.width) - 7);
                this.advancedColor.y = 3;
                if (this.useNoColorSelector)
                {
                    this.noColor.x = ((this.advancedColor.x - this.noColor.width) - 4);
                };
            };
            this.addChild(this.panel);
            stage.addEventListener(MouseEvent.CLICK, this.onClickOutside, false, 0, true);
        }

        public function onRollOutColors(_arg_1:MouseEvent):void
        {
            if (this.panel != null)
            {
                this.panel.colors.face_borders.visible = false;
            };
            this.updateColors(this.selectedColor, true);
        }

        public function onClickOutside(_arg_1:MouseEvent):void
        {
            if (this.advancedColorPanel == null)
            {
                if (!((this.panel.contains(DisplayObject(_arg_1.target))) || (this.cpicker.contains(DisplayObject(_arg_1.target)))))
                {
                    this.setIsOpened(false);
                };
            };
        }

        private function onClicks(_arg_1:MouseEvent):void
        {
            this.click((_arg_1.currentTarget as MovieClip));
        }

        private function populateColorPanel():*
        {
            var _local_2:Number;
            var _local_3:MovieClip;
            var _local_8:Object;
            var _local_1:Array = this._colors.slice();
            var _local_4:Number = 0;
            var _local_5:Number = 0;
            var _local_6:Number = 0;
            var _local_7:MovieClip = (this.panel.getChildByName("colors") as MovieClip);
            while (_local_1.length)
            {
                _local_2 = Number(_local_1.shift());
                _local_8 = ColorToRGB(_local_2);
                _local_3 = (new ColorBox(_local_8) as MovieClip);
                _local_3.name = ("single_" + _local_6);
                _local_7.addChild(_local_3);
                _local_3.addEventListener(MouseEvent.ROLL_OVER, this.over, false, 0, true);
                _local_3.addEventListener(MouseEvent.ROLL_OUT, this.out, false, 0, true);
                _local_3.addEventListener(MouseEvent.CLICK, this.onClicks, false, 0, true);
                if (_local_2 == this.selectedColor)
                {
                    this.selectedColorMC = _local_3;
                };
                if ((((_local_6 % this._columns) == 0) && (_local_6 > 0)))
                {
                    _local_5 = (_local_5 + _local_3.height);
                    _local_4 = 0;
                };
                _local_3.x = _local_4;
                _local_3.y = _local_5;
                _local_4 = (_local_4 + _local_3.width);
                _local_6++;
            };
        }

        public function getStandardColors():Array
        {
            var _local_11:*;
            var _local_1:Array = [];
            var _local_2:Number = 0xFFFFFF;
            var _local_3:Number = 0x3300;
            var _local_4:Number = 0x320100;
            var _local_5:Number = 0x9900FF;
            var _local_6:Number = 51;
            var _local_7:Number = 10026753;
            var _local_8:Number = _local_2;
            var _local_9:Number = _local_2;
            var _local_10:* = 0;
            while (_local_10 < 12)
            {
                _local_11 = 0;
                while (_local_11 < 21)
                {
                    if (_local_11 > 0)
                    {
                        if (_local_11 == 18)
                        {
                            _local_8 = 0;
                        }
                        else
                        {
                            if (_local_11 == 19)
                            {
                                _local_8 = this._baseColors[_local_10];
                            }
                            else
                            {
                                if (_local_11 == 20)
                                {
                                    _local_8 = 0;
                                }
                                else
                                {
                                    if ((((_local_11 % 6) == 0) && (_local_11 > 0)))
                                    {
                                        _local_8 = (_local_8 - _local_4);
                                    }
                                    else
                                    {
                                        _local_8 = (_local_8 - _local_3);
                                    };
                                };
                            };
                        };
                    };
                    _local_1.push(_local_8);
                    _local_11++;
                };
                if (_local_10 == 5)
                {
                    _local_9 = (_local_9 - _local_7);
                }
                else
                {
                    _local_9 = (_local_9 - _local_6);
                };
                _local_8 = _local_9;
                _local_10++;
            };
            _local_1.reverse();
            return (_local_1);
        }

        public function set selectedColor(_arg_1:Number):void
        {
            this._color = _arg_1;
            this.updateColors(_arg_1, true);
            this.updateface();
        }

        public function get selectedColor():Number
        {
            if (this.hover)
            {
                return (this.hoverColor);
            };
            return (this._color);
        }

        public function set direction(_arg_1:String):*
        {
            this._direction = _arg_1;
        }

        public function get direction():String
        {
            return (this._direction);
        }

        public function set columns(_arg_1:Number):void
        {
            this._columns = _arg_1;
        }

        public function get columns():Number
        {
            return (this._columns);
        }

        public function set allowUserColor(_arg_1:Boolean):*
        {
            this._allowUserColor = _arg_1;
        }

        public function get allowUserColor():Boolean
        {
            return (this._allowUserColor);
        }

        public function set colors(_arg_1:Array):*
        {
            this._colors = _arg_1;
        }

        public function get colors():Array
        {
            return (this._colors);
        }

        public function get useAdvancedColorSelector():Boolean
        {
            return (this._useAdvColors);
        }

        public function set useAdvancedColorSelector(_arg_1:Boolean):void
        {
            this._useAdvColors = _arg_1;
        }

        public function get useNoColorSelector():Boolean
        {
            return (this._useNoColor);
        }

        public function set useNoColorSelector(_arg_1:Boolean):void
        {
            this._useNoColor = _arg_1;
        }

        public function setAdvancedColorsMatrix(_arg_1:String, _arg_2:Array, _arg_3:Array, _arg_4:Array):void
        {
            this.m_fillType = _arg_1;
            this.m_colors = _arg_2;
            this.m_alphas = _arg_3;
            this.m_ratios = _arg_4;
        }

        public function getRGB():String
        {
            return (ColorPicker2.ColorToString(this.selectedColor));
        }

        private function RGBtoColor(_arg_1:Object):int
        {
            var _local_2:int;
            _local_2 = ((_local_2 | _arg_1.red) << 16);
            _local_2 = (_local_2 | (_arg_1.green << 8));
            return (_local_2 | _arg_1.blue);
        }

        private function updateColors(_arg_1:Number, _arg_2:Boolean):*
        {
            var _local_4:MovieClip;
            if (_arg_1 < 0)
            {
                this.cpicker.nocolor_face.visible = true;
            }
            else
            {
                this.cpicker.nocolor_face.visible = false;
            };
            var _local_3:* = ColorToRGB(_arg_1);
            if (this.panel != null)
            {
                _local_4 = MovieClip(this.panel.getChildByName("color_display"));
                _local_4.transform.colorTransform = new ColorTransform(1, 1, 1, 1, _local_3.red, _local_3.green, _local_3.blue, 0);
                if (_arg_2)
                {
                    _local_4 = MovieClip(this.panel.getChildByName("color_input"));
                    _local_4.color = _arg_1;
                };
            };
        }

        private function updateface():void
        {
            var _local_1:* = ColorToRGB(this.selectedColor);
            this.cpicker.face.transform.colorTransform = new ColorTransform(1, 1, 1, 1, _local_1.red, _local_1.green, _local_1.blue, 0);
        }

        private function over(_arg_1:MouseEvent):*
        {
            var _local_2:* = (_arg_1.currentTarget as MovieClip);
            var _local_3:* = _local_2.color;
            this.hover = true;
            this.hoverColor = this.RGBtoColor(_local_3);
            this.updateColors(this.hoverColor, true);
            _local_2 = MovieClip(this.panel.getChildByName("colors")).getChildByName("face_borders");
            _local_2.x = MovieClip(_arg_1.currentTarget).x;
            _local_2.y = MovieClip(_arg_1.currentTarget).y;
            _local_2.visible = true;
            this.dispatchEvent(new Event("ROLL_OVER"));
        }

        private function out(_arg_1:MouseEvent):*
        {
            this.hover = false;
            this.dispatchEvent(new Event("ROLL_OUT"));
        }

        public function click(_arg_1:MovieClip):*
        {
            var _local_2:*;
            if (_arg_1 == this.advancedColor)
            {
                this.setIsOpened(false);
                this.createAdvancedColorPanel(this.selectedColor);
                this.selectedColor = this._opening_color;
            }
            else
            {
                _local_2 = _arg_1.color;
                this.selectedColor = this.RGBtoColor(_local_2);
                try
                {
                    this.setIsOpened(false);
                }
                catch(e)
                {
                };
                this.dispatchEvent(new Event("CHANGE"));
            };
        }

        private function createAdvancedColorPanel(_arg_1:Number):void
        {
            this.advancedColorPanel = (new AdvColorPanel(ColorToRGB(_arg_1)) as MovieClip);
            this.advancedColorPanel.name = "advancedColorPanel";
            this.addChild(this.advancedColorPanel);
            switch (this.direction)
            {
                case ColorPicker2.DOWN_LEFT:
                    this.advancedColorPanel.x = ((this.cpicker.x - this.advancedColorPanel.width) + this.cpicker.width);
                    this.advancedColorPanel.y = ((this.cpicker.y + this.cpicker.height) + 5);
                    return;
                case ColorPicker2.UP_LEFT:
                    this.panel.x = ((this.cpicker.x + this.cpicker.width) - this.advancedColorPanel.width);
                    this.panel.y = ((this.cpicker.y - this.advancedColorPanel.height) - 5);
                    return;
                case ColorPicker2.UP_RIGHT:
                    this.panel.x = this.cpicker.x;
                    this.panel.y = ((this.cpicker.y - this.advancedColorPanel.height) - 5);
                    return;
                case ColorPicker2.DOWN_RIGHT:
                default:
                    this.advancedColorPanel.x = this.cpicker.x;
                    this.advancedColorPanel.y = ((this.cpicker.y + this.cpicker.height) + 5);
            };
        }

        public function unload(_arg_1:MovieClip):*
        {
            this.removeChild(this.advancedColorPanel);
        }

        public function changed(_arg_1:String):*
        {
            if (_arg_1.charAt(0) == "#")
            {
                _arg_1 = _arg_1.substr(1);
            };
            this._color = ColorPicker2.StringToColor(_arg_1);
            this.updateColors(this._color, false);
        }

        public function openMC(_arg_1:MouseEvent):void
        {
            this.setIsOpened((!(this.getIsOpened())));
        }

        internal function frame1():*
        {
            stop();
        }


    }
}//package org.sepy.ColorPicker

