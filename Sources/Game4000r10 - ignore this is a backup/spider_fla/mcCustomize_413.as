// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//spider_fla.mcCustomize_413

package spider_fla
{
    import flash.display.MovieClip;
    import flash.display.SimpleButton;
    import org.sepy.ColorPicker.ColorPicker2;
    import flash.text.TextField;
    import liteAssets.draw.colorSets;
    import liteAssets.draw.colorPicker;
    import flash.events.Event;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import flash.system.*;
    import flash.text.*;
    import flash.net.*;
    import flash.ui.*;
    import liteAssets.draw.*;
    import flash.media.*;
    import flash.utils.*;
    import flash.filters.*;
    import flash.external.*;
    import flash.accessibility.*;
    import flash.errors.*;
    import flash.net.drm.*;
    import flash.text.ime.*;

    public dynamic class mcCustomize_413 extends MovieClip 
    {

        public var bg:MovieClip;
        public var btnClose:SimpleButton;
        public var btnColor:MovieClip;
        public var btnLeft:SimpleButton;
        public var btnRight:SimpleButton;
        public var cpEye:ColorPicker2;
        public var cpHair:ColorPicker2;
        public var cpSkin:ColorPicker2;
        public var submit:SimpleButton;
        public var txtHair:TextField;
        public var rootClass:*;
        public var avt:Avatar;
        public var backData:*;
        public var HairStyle:Array;
        public var intHairStyleIndex:int;
        public var arrColors:*;
        public var arrEyeColors:*;
        public var mcSets:colorSets;

        public function mcCustomize_413()
        {
            addFrameScript(0, this.frame1, 19, this.frame20, 35, this.frame36);
            this.__setProp_cpEye_mcCustomize_cptabs_0();
            this.__setProp_cpSkin_mcCustomize_Layer22_0();
            this.__setProp_cpHair_mcCustomize_Layer23_0();
        }

        public function onColorClick(_arg_1:Event):*
        {
            if (this.rootClass.stage.getChildByName("mcColorPicker"))
            {
                return;
            };
            var _local_2:colorPicker = new colorPicker();
            _local_2.name = "mcColorPicker";
            this.rootClass.stage.addChild(_local_2);
        }

        public function onCloseClick(_arg_1:Event):*
        {
            if (this.avt.objData.HairID != this.backData.HairID)
            {
                this.avt.objData.HairID = this.backData.HairID;
                this.avt.objData.strHairName = this.backData.strHairName;
                this.avt.objData.strHairFilename = this.backData.strHairFilename;
                this.avt.pMC.loadHair();
            };
            this.avt.objData.intColorSkin = this.backData.intColorSkin;
            this.avt.objData.intColorHair = this.backData.intColorHair;
            this.avt.objData.intColorEye = this.backData.intColorEye;
            this.avt.pMC.updateColor();
            MovieClip(Game.root).mixer.playSound("Click");
            gotoAndPlay("out");
        }

        public function onSaveClick(_arg_1:Event):*
        {
            if (((((!(this.backData.HairID == this.avt.objData.HairID)) || (!(this.backData.intColorSkin == this.avt.objData.intColorSkin))) || (!(this.backData.intColorHair == this.avt.objData.intColorHair))) || (!(this.backData.intColorEye == this.avt.objData.intColorEye))))
            {
                this.rootClass.world.sendChangeColorRequest(this.avt.objData.intColorSkin, this.avt.objData.intColorHair, this.avt.objData.intColorEye, this.avt.objData.HairID);
            };
            MovieClip(Game.root).mixer.playSound("Click");
            gotoAndPlay("out");
        }

        public function nextHairStyle(_arg_1:Event):*
        {
            if (_arg_1.currentTarget.name == "btnRight")
            {
                this.intHairStyleIndex = ((this.intHairStyleIndex + 1) % this.HairStyle.length);
            }
            else
            {
                if (_arg_1.currentTarget.name == "btnLeft")
                {
                    this.intHairStyleIndex = (((this.intHairStyleIndex + this.HairStyle.length) - 1) % this.HairStyle.length);
                };
            };
            this.avt.objData.HairID = this.HairStyle[this.intHairStyleIndex].HairID;
            this.avt.objData.strHairName = this.HairStyle[this.intHairStyleIndex].sName;
            this.avt.objData.strHairFilename = this.HairStyle[this.intHairStyleIndex].sFile;
            this.txtHair.text = this.avt.objData.strHairName;
            this.avt.pMC.loadHair();
        }

        public function onColorSelect(_arg_1:Event):void
        {
            switch (_arg_1.target.name)
            {
                case "cpSkin":
                    this.avt.objData.intColorSkin = _arg_1.target.selectedColor;
                    break;
                case "cpEye":
                    this.avt.objData.intColorEye = _arg_1.target.selectedColor;
                    break;
                case "cpHair":
                    this.avt.objData.intColorHair = _arg_1.target.selectedColor;
                    break;
            };
            this.avt.pMC.updateColor();
        }

        public function onItemRollOver(_arg_1:Event):void
        {
            var _local_2:* = new Object();
            _local_2.intColorSkin = this.avt.objData.intColorSkin;
            _local_2.intColorHair = this.avt.objData.intColorHair;
            _local_2.intColorEye = this.avt.objData.intColorEye;
            _local_2.intColorBase = this.avt.objData.intColorBase;
            _local_2.intColorTrim = this.avt.objData.intColorTrim;
            _local_2.intColorAccessory = this.avt.objData.intColorAccessory;
            switch (_arg_1.target.name)
            {
                case "cpSkin":
                    _local_2.intColorSkin = _arg_1.target.selectedColor;
                    break;
                case "cpEye":
                    _local_2.intColorEye = _arg_1.target.selectedColor;
                    break;
                case "cpHair":
                    _local_2.intColorHair = _arg_1.target.selectedColor;
                    break;
            };
            this.avt.pMC.updateColor(_local_2);
        }

        public function onItemRollOut(_arg_1:Event):void
        {
            this.avt.pMC.updateColor();
        }

        internal function __setProp_cpEye_mcCustomize_cptabs_0():*
        {
            try
            {
                this.cpEye["componentInspectorSetting"] = true;
            }
            catch(e:Error)
            {
            };
            this.cpEye.allowUserColor = true;
            this.cpEye.selectedColor = 0;
            this.cpEye.columns = 21;
            this.cpEye.direction = "DL";
            this.cpEye.useAdvancedColorSelector = true;
            this.cpEye.useNoColorSelector = false;
            try
            {
                this.cpEye["componentInspectorSetting"] = false;
            }
            catch(e:Error)
            {
            };
        }

        internal function __setProp_cpSkin_mcCustomize_Layer22_0():*
        {
            try
            {
                this.cpSkin["componentInspectorSetting"] = true;
            }
            catch(e:Error)
            {
            };
            this.cpSkin.allowUserColor = true;
            this.cpSkin.selectedColor = 0;
            this.cpSkin.columns = 21;
            this.cpSkin.direction = "DL";
            this.cpSkin.useAdvancedColorSelector = true;
            this.cpSkin.useNoColorSelector = false;
            try
            {
                this.cpSkin["componentInspectorSetting"] = false;
            }
            catch(e:Error)
            {
            };
        }

        internal function __setProp_cpHair_mcCustomize_Layer23_0():*
        {
            try
            {
                this.cpHair["componentInspectorSetting"] = true;
            }
            catch(e:Error)
            {
            };
            this.cpHair.allowUserColor = true;
            this.cpHair.selectedColor = 0;
            this.cpHair.columns = 21;
            this.cpHair.direction = "DL";
            this.cpHair.useAdvancedColorSelector = true;
            this.cpHair.useNoColorSelector = false;
            try
            {
                this.cpHair["componentInspectorSetting"] = false;
            }
            catch(e:Error)
            {
            };
        }

        internal function frame1():*
        {
            this.rootClass = MovieClip(stage.getChildAt(0));
            this.avt = this.rootClass.world.myAvatar;
            this.backData = new Object();
            this.backData.HairID = this.avt.objData.HairID;
            this.backData.strHairName = this.avt.objData.strHairName;
            this.backData.strHairFilename = this.avt.objData.strHairFilename;
            this.backData.intColorSkin = this.avt.objData.intColorSkin;
            this.backData.intColorHair = this.avt.objData.intColorHair;
            this.backData.intColorEye = this.avt.objData.intColorEye;
            this.btnColor.addEventListener(MouseEvent.CLICK, this.onColorClick, false, 0, true);
            this.btnClose.addEventListener(MouseEvent.CLICK, this.onCloseClick, false, 0, true);
            this.submit.addEventListener(MouseEvent.CLICK, this.onSaveClick, false, 0, true);
            this.HairStyle = this.rootClass.world.hairshopinfo.hair;
            this.intHairStyleIndex = -1;
            this.btnLeft.addEventListener(MouseEvent.CLICK, this.nextHairStyle, false, 0, true);
            this.btnRight.addEventListener(MouseEvent.CLICK, this.nextHairStyle, false, 0, true);
            this.arrColors = [65793, 0xFFFFFF, 12767958, 9673634, 8556972, 5398908, 4478310, 2500663, 3422539, 4541285, 6182021, 3618922, 2102889, 8476790, 9319279, 4928583, 14188924, 2436920, 6593232, 4817850, 3366536, 3559294, 1977414, 9622526, 10074585, 13557484, 5220272, 7715142, 5674563, 5668932, 4808462, 4020272, 3560001, 4421735, 5405282, 3433818, 3033928, 3753268, 14019773, 10540396, 0xFFCC00, 14922046, 11509315, 11040791, 13597462, 14515004, 10900510, 16777164, 16777113, 16509316, 13026702, 8488053, 0x990000, 0x660000, 4786437, 15230291, 13382701, 12927265, 10234126, 10053171, 7753511, 9322016, 7746331, 8601921, 6041135, 4465190, 13088131, 9602663, 8218929, 15388042, 14658389, 15982797, 15121555, 14460011, 14121559, 13001261, 3157797, 13092792, 5197887, 7497554, 4008995, 6178103, 8542790, 7027237, 3678742, 5977124, 9265949, 5127967, 10000828, 0xFFFF, 3381657, 26367, 2635172, 91294, 13158, 0xFFFF00, 16777062, 0xFF9900, 0xFF00, 39219, 7065902, 0xFF0000, 11046487, 4536088, 0x993300, 16724940, 16724869, 10432464, 4925009, 0x6600CC];
            this.arrEyeColors = [65793, 0xFFFFFF, 10000828, 8556972, 5398908, 0xFFFF, 3381657, 10074585, 4817850, 3366536, 3559294, 26367, 2635172, 91294, 2500663, 1977414, 0xFFFF00, 16777062, 14922046, 11040791, 0xFF9900, 0xFFCC00, 0xFF00, 39219, 7065902, 5674563, 4808462, 3753268, 0xFF0000, 0x990000, 8601921, 6041135, 4465190, 11046487, 4536088, 10053171, 7753511, 9322016, 7746331, 0x993300, 0x660000, 16724940, 10432464, 4925009, 0x6600CC];
            this.cpSkin.addEventListener("CHANGE", this.onColorSelect, false, 0, true);
            this.cpEye.addEventListener("CHANGE", this.onColorSelect, false, 0, true);
            this.cpHair.addEventListener("CHANGE", this.onColorSelect, false, 0, true);
            this.cpSkin.addEventListener("ROLL_OVER", this.onItemRollOver, false, 0, true);
            this.cpEye.addEventListener("ROLL_OVER", this.onItemRollOver, false, 0, true);
            this.cpHair.addEventListener("ROLL_OVER", this.onItemRollOver, false, 0, true);
            this.cpSkin.addEventListener("ROLL_OUT", this.onItemRollOut, false, 0, true);
            this.cpEye.addEventListener("ROLL_OUT", this.onItemRollOut, false, 0, true);
            this.cpHair.addEventListener("ROLL_OUT", this.onItemRollOut, false, 0, true);
            this.cpSkin.selectedColor = this.avt.objData.intColorSkin;
            this.cpHair.selectedColor = this.avt.objData.intColorHair;
            this.cpEye.selectedColor = this.avt.objData.intColorEye;
            this.txtHair.text = this.avt.objData.strHairName;
            if (((!(getChildByName("mcColorSets"))) && (this.rootClass.litePreference.data.bColorSets)))
            {
                this.mcSets = new colorSets(this.rootClass);
                this.mcSets.name = "mcColorSets";
                this.mcSets.mode = "mcCustomize";
                this.mcSets.y = 224;
                this.mcSets.onUpdate();
                addChild(this.mcSets);
                setChildIndex(this.mcSets, 0);
            };
        }

        internal function frame20():*
        {
            stop();
        }

        internal function frame36():*
        {
            MovieClip(parent).onClose();
        }


    }
}//package spider_fla

