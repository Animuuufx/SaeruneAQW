// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//org.sepy.ColorPicker.HLSRGB

package org.sepy.ColorPicker
{
    import org.sepy.ColorPicker.RGB;
    import org.sepy.ColorPicker.*;

    internal class HLSRGB 
    {

        private var _red:Number = 0;
        private var _green:Number = 0;
        private var _blue:Number = 0;
        private var _hue:Number = 0;
        private var _luminance:Number = 0;
        private var _saturation:Number = 0;


        public function get red():Number
        {
            return (this._red);
        }

        public function set red(_arg_1:Number):void
        {
            this._red = _arg_1;
            this.ToHLS();
        }

        public function get green():Number
        {
            return (this._green);
        }

        public function set green(_arg_1:Number):void
        {
            this._green = _arg_1;
            this.ToHLS();
        }

        public function get blue():Number
        {
            return (this._blue);
        }

        public function set blue(_arg_1:Number):void
        {
            this._blue = _arg_1;
            this.ToHLS();
        }

        public function get luminance():Number
        {
            return (this._luminance);
        }

        public function set luminance(_arg_1:Number):void
        {
            if (((_arg_1 < 0) || (_arg_1 > 1)))
            {
                trace((_arg_1 + " exceeds luminance bounds.  Luminance must be between 0.0 and 1.0"));
            }
            else
            {
                this._luminance = _arg_1;
                this.ToRGB();
            };
        }

        public function get hue():Number
        {
            return (this._hue);
        }

        public function set hue(_arg_1:Number):void
        {
            if (((_arg_1 < 0) || (_arg_1 > 360)))
            {
                trace((_arg_1 + " exceeds hue bounds.  Hue must be between 0.0 and 360.0"));
            }
            else
            {
                this._hue = _arg_1;
                this.ToRGB();
            };
        }

        public function get saturation():Number
        {
            return (this._saturation);
        }

        public function set saturation(_arg_1:Number):void
        {
            if (((_arg_1 < 0) || (_arg_1 > 1)))
            {
                trace((_arg_1 + "exceeds saturation bounds.  Saturation must be between 0.0 and 1.0"));
            }
            else
            {
                this._saturation = _arg_1;
                this.ToRGB();
            };
        }

        public function get color():RGB
        {
            return (new RGB(this._red, this._green, this._blue));
        }

        public function getRGB():Number
        {
            return (((this._red << 16) | (this._green << 8)) | this._blue);
        }

        public function set color(_arg_1:RGB):void
        {
            this._red = _arg_1.r;
            this._green = _arg_1.g;
            this._blue = _arg_1.b;
            this.ToHLS();
        }

        public function lightenBy(_arg_1:Number):void
        {
            this._luminance = (this._luminance * (1 + _arg_1));
            if (this._luminance > 1)
            {
                this._luminance = 1;
            };
            this.ToRGB();
        }

        public function darkenBy(_arg_1:Number):void
        {
            this._luminance = (this._luminance * _arg_1);
            this.ToRGB();
        }

        private function ToHLS():void
        {
            var _local_5:Number;
            var _local_6:Number;
            var _local_7:Number;
            var _local_1:Number = Math.min(this._red, Math.min(this._green, this._blue));
            var _local_2:Number = Math.max(this._red, Math.max(this._green, this._blue));
            var _local_3:Number = (_local_2 - _local_1);
            var _local_4:Number = (_local_2 + _local_1);
            this._luminance = (_local_4 / 510);
            if (_local_2 == _local_1)
            {
                this._saturation = 0;
                this._hue = 0;
            }
            else
            {
                _local_5 = ((_local_2 - this._red) / _local_3);
                _local_6 = ((_local_2 - this._green) / _local_3);
                _local_7 = ((_local_2 - this._blue) / _local_3);
                this._saturation = ((this._luminance <= 0.5) ? (_local_3 / _local_4) : (_local_3 / (510 - _local_4)));
                if (this._red == _local_2)
                {
                    this._hue = (60 * ((6 + _local_7) - _local_6));
                }
                else
                {
                    if (this._green == _local_2)
                    {
                        this._hue = (60 * ((2 + _local_5) - _local_7));
                    }
                    else
                    {
                        if (this._blue == _local_2)
                        {
                            this._hue = (60 * ((4 + _local_6) - _local_5));
                        };
                    };
                };
                this._hue = (this._hue % 360);
            };
        }

        private function ToRGB():void
        {
            var _local_1:Number;
            var _local_2:Number;
            if (this._saturation == 0)
            {
                this._red = (this._green = (this._blue = (this._luminance * 0xFF)));
            }
            else
            {
                if (this._luminance <= 0.5)
                {
                    _local_2 = (this._luminance + (this._luminance * this._saturation));
                }
                else
                {
                    _local_2 = ((this._luminance + this._saturation) - (this._luminance * this._saturation));
                };
                _local_1 = ((2 * this._luminance) - _local_2);
                this._red = this.ToRGB1(_local_1, _local_2, (this._hue + 120));
                this._green = this.ToRGB1(_local_1, _local_2, this._hue);
                this._blue = this.ToRGB1(_local_1, _local_2, (this._hue - 120));
            };
        }

        private function ToRGB1(_arg_1:Number, _arg_2:Number, _arg_3:Number):Number
        {
            if (_arg_3 > 360)
            {
                _arg_3 = (_arg_3 - 360);
            }
            else
            {
                if (_arg_3 < 0)
                {
                    _arg_3 = (_arg_3 + 360);
                };
            };
            if (_arg_3 < 60)
            {
                _arg_1 = (_arg_1 + (((_arg_2 - _arg_1) * _arg_3) / 60));
            }
            else
            {
                if (_arg_3 < 180)
                {
                    _arg_1 = _arg_2;
                }
                else
                {
                    if (_arg_3 < 240)
                    {
                        _arg_1 = (_arg_1 + (((_arg_2 - _arg_1) * (240 - _arg_3)) / 60));
                    };
                };
            };
            return (_arg_1 * 0xFF);
        }

        public function toString():String
        {
            return (((((((((((("[R:" + this.red) + ", G:") + this.green) + ", B:") + this.blue) + ", H:") + this.hue) + ", S:") + this.saturation) + ", L:") + this.luminance) + "]");
        }


    }
}//package org.sepy.ColorPicker

