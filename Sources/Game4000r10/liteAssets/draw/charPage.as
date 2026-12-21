// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.draw.charPage

package liteAssets.draw
{
    import flash.display.MovieClip;
    import flash.display.SimpleButton;
    import characterA_fla.movFaction_73;
    import flash.text.TextField;
    import flash.net.URLLoader;
    import flash.net.URLVariables;
    import flash.events.MouseEvent;
    import flash.events.Event;
    import flash.display.*;
    import flash.events.*;
    import flash.text.*;
    import flash.net.*;
    import flash.utils.*;
    import fl.data.*;
    import flash.filters.*;
    import fl.events.*;

    public class charPage extends MovieClip 
    {

        public var btCharPage:MovieClip;
        public var btClose:SimpleButton;
        public var mcCharUI:MovieClip;
        public var movFaction:movFaction_73;
        public var txtAlignment:TextField;
        public var txtArmor:TextField;
        public var txtCape:TextField;
        public var txtClassName:TextField;
        public var txtGuildName:TextField;
        public var txtHelm:TextField;
        public var txtLvl:TextField;
        public var txtMisc:TextField;
        public var txtPet:TextField;
        public var txtUserName:TextField;
        public var txtWeapon:TextField;
        internal var charPageLoader:URLLoader;
        internal var userName:String;
        internal var rootClass:MovieClip;
        internal var flashvars:URLVariables;
        internal var _tempMC:AvatarMC;
        private var petMC:PetMC;

        public function charPage(_arg_1:MovieClip, _arg_2:String)
        {
            this.rootClass = _arg_1;
            this.x = 205;
            this.y = 80;
            this.visible = false;
            this.userName = _arg_2;
            this.charPageLoader = new URLLoader();
            this.charPageLoader.addEventListener(Event.COMPLETE, this.onCharPage, false, 0, true);
            this.charPageLoader.load(new URLRequest(((this.rootClass.getGamePath() + "api/charpage/fvars?id=") + this.userName)));
            this.btCharPage.addEventListener(MouseEvent.CLICK, this.onBtCharPage, false, 0, true);
            this.btClose.addEventListener(MouseEvent.CLICK, this.onBtClose, false, 0, true);
            this.txtClassName.addEventListener(MouseEvent.CLICK, this.onWiki, false, 0, true);
            this.txtWeapon.addEventListener(MouseEvent.CLICK, this.onWiki, false, 0, true);
            this.txtArmor.addEventListener(MouseEvent.CLICK, this.onWiki, false, 0, true);
            this.txtHelm.addEventListener(MouseEvent.CLICK, this.onWiki, false, 0, true);
            this.txtCape.addEventListener(MouseEvent.CLICK, this.onWiki, false, 0, true);
            this.txtPet.addEventListener(MouseEvent.CLICK, this.onWiki, false, 0, true);
            this.txtMisc.addEventListener(MouseEvent.CLICK, this.onWiki, false, 0, true);
        }

        public function onWiki(_arg_1:MouseEvent):void
        {
            if (_arg_1.currentTarget.text == "None")
            {
                return;
            };
            navigateToURL(new URLRequest(("http://aqwwiki.wikidot.com/" + _arg_1.currentTarget.text)), "_blank");
        }

        public function onDrag(_arg_1:MouseEvent):void
        {
            this.startDrag();
        }

        public function onStopDrag(_arg_1:MouseEvent):void
        {
            this.stopDrag();
        }

        public function onCharPage(_arg_1:Event):void
        {
            var _local_3:Class;
            var _local_4:*;
            var _local_5:*;
            if (((_arg_1.target.data == "Hidden") || (_arg_1.target.data == "Empty")))
            {
                _local_3 = this.rootClass.world.getClass("ModalMC");
                _local_4 = new (_local_3)();
                _local_5 = {};
                _local_5.strBody = ("User not found: " + this.userName);
                _local_5.params = {};
                _local_5.glow = "red,medium";
                _local_5.btns = "mono";
                this.rootClass.stage.addChild(_local_4);
                _local_4.init(_local_5);
                return;
            };
            this.flashvars = new URLVariables(_arg_1.target.data.substring(1).replace("+", "%2B"));
            this.txtUserName.text = this.flashvars.strName;
            this.txtLvl.text = this.flashvars.intLevel.split(" -")[0];
            if (this.flashvars.intLevel.indexOf(" Guild") > -1)
            {
                this.txtGuildName.text = this.flashvars.intLevel.split("--- ")[1].substring(0, (this.flashvars.intLevel.split("--- ")[1].length - 6));
            }
            else
            {
                this.txtGuildName.text = "None";
            };
            this.txtClassName.text = this.flashvars.strClassName;
            if (this.txtClassName.text == "")
            {
                this.txtClassName.text = "None";
            };
            this.txtWeapon.text = this.flashvars.strWeaponName;
            if (this.txtWeapon.text == "")
            {
                this.txtWeapon.text = "None";
            };
            this.txtArmor.text = this.flashvars.strArmorName;
            if (this.txtArmor.text == "")
            {
                this.txtArmor.text = "None";
            };
            this.txtHelm.text = this.flashvars.strHelmName;
            if (this.txtHelm.text == "")
            {
                this.txtHelm.text = "None";
            };
            this.txtCape.text = this.flashvars.strCapeName;
            if (this.txtCape.text == "")
            {
                this.txtCape.text = "None";
            };
            this.txtPet.text = this.flashvars.strPetName;
            if (this.txtPet.text == "")
            {
                this.txtPet.text = "None";
            };
            if (this.flashvars.strMiscName)
            {
                this.txtMisc.text = this.flashvars.strMiscName;
                if (this.txtMisc.text == "")
                {
                    this.txtMisc.text = "None";
                };
            }
            else
            {
                this.txtMisc.text = "None";
            };
            var _local_2:String = this.flashvars.strFaction;
            this.txtAlignment.text = _local_2;
            if (_local_2 == "Neutral")
            {
                this.movFaction.gotoAndStop(2);
            };
            if (_local_2 == "Good")
            {
                this.movFaction.gotoAndStop(3);
            };
            if (_local_2 == "Evil")
            {
                this.movFaction.gotoAndStop(4);
            };
            if (_local_2 == "Chaos")
            {
                this.movFaction.gotoAndStop(5);
            };
            this._tempMC = new AvatarMC();
            this._tempMC.world = this.rootClass.world;
            this.copyTo(this._tempMC.mcChar);
            this._tempMC.hideHPBar();
            this._tempMC.name = "DisplayMC";
            this.mcCharUI.mcBG.addChild(this._tempMC);
            this._tempMC.x = 250;
            this._tempMC.y = -30;
            this._tempMC.scaleX = (this._tempMC.scaleX * -3);
            this._tempMC.scaleY = (this._tempMC.scaleY * 3);
            this.visible = true;
        }

        public function getAchievement(_arg_1:int):int
        {
            if (((_arg_1 < 0) || (_arg_1 > 31)))
            {
                return (-1);
            };
            var _local_2:* = this.flashvars.ia1;
            if (_local_2 == null)
            {
                return (-1);
            };
            return (((_local_2 & Math.pow(2, _arg_1)) == 0) ? 0 : 1);
        }

        public function copyTo(_arg_1:MovieClip):void
        {
            var _local_5:*;
            var _local_6:*;
            var _local_2:* = undefined;
            var _local_3:Avatar = new Avatar(this.rootClass);
            _local_3.isCharPage = true;
            _local_3.pnm = this.rootClass.world.myAvatar.pnm;
            _local_3.objData = this.rootClass.copyObj(this.rootClass.world.myAvatar.objData);
            this._tempMC.pAV = _local_3;
            this._tempMC.pAV.pMC = this._tempMC;
            this._tempMC.pAV.objData.intColorHair = this.flashvars.intColorHair;
            this._tempMC.pAV.objData.intColorSkin = this.flashvars.intColorSkin;
            this._tempMC.pAV.objData.intColorEye = this.flashvars.intColorEye;
            this._tempMC.pAV.objData.intColorBase = this.flashvars.intColorBase;
            this._tempMC.pAV.objData.intColorTrim = this.flashvars.intColorTrim;
            this._tempMC.pAV.objData.intColorAccessory = this.flashvars.intColorAccessory;
            this._tempMC.pAV.objData.strHairFilename = this.flashvars.strHairFile;
            this._tempMC.pAV.objData.strHairName = this.flashvars.strHairName;
            this._tempMC.pAV.objData.eqp = {};
            this._tempMC.pAV.objData.eqp.co = {};
            this._tempMC.pAV.objData.eqp.co["sFile"] = this.flashvars.strClassFile;
            this._tempMC.pAV.objData.eqp.co["sLink"] = this.flashvars.strClassLink;
            this._tempMC.pAV.objData.eqp.Weapon = {};
            this._tempMC.pAV.objData.eqp.Weapon["sFile"] = this.flashvars.strWeaponFile;
            this._tempMC.pAV.objData.eqp.Weapon["sLink"] = this.flashvars.strWeaponLink;
            this._tempMC.pAV.objData.eqp.Weapon["sType"] = this.flashvars.strWeaponType;
            this._tempMC.pAV.objData.eqp.ba = {};
            this._tempMC.pAV.objData.eqp.ba["sFile"] = this.flashvars.strCapeFile;
            this._tempMC.pAV.objData.eqp.ba["sLink"] = this.flashvars.strCapeLink;
            this._tempMC.pAV.objData.eqp.he = {};
            this._tempMC.pAV.objData.eqp.he["sFile"] = this.flashvars.strHelmFile;
            this._tempMC.pAV.objData.eqp.he["sLink"] = this.flashvars.strHelmLink;
            this._tempMC.pAV.objData.eqp.mi = {};
            this._tempMC.pAV.objData.eqp.mi["sFile"] = this.flashvars.strMiscFile;
            this._tempMC.pAV.objData.eqp.mi["sLink"] = this.flashvars.strMiscLink;
            this._tempMC.pAV.objData.strGender = this.flashvars.strGender;
            this._tempMC.strGender = this.flashvars.strGender;
            this._tempMC.pAV.dataLeaf.showHelm = ((!(this.flashvars.strHelmFile == "none")) && (this.getAchievement(1) == 0));
            this._tempMC.pAV.dataLeaf.showCloak = ((!(this.flashvars.strCapeFile == "none")) && (this.getAchievement(0) == 0));
            this._tempMC.pAV.isCharPage = true;
            var _local_4:* = ["cape", "backhair", "robe", "backrobe"];
            for (_local_2 in _local_4)
            {
                if (typeof(_arg_1[_local_4[_local_2]]) != undefined)
                {
                    _arg_1[_local_4[_local_2]].visible = false;
                };
            };
            if (((!(this._tempMC.pAV.dataLeaf.showHelm)) || (this._tempMC.pAV.objData.eqp.he.sFile == "none")))
            {
                this._tempMC.loadHair();
            };
            for (_local_5 in this._tempMC.pAV.objData.eqp)
            {
                _local_6 = this._tempMC.pAV.objData.eqp[_local_5];
                switch (_local_5)
                {
                    case "Weapon":
                        this._tempMC.loadWeapon(_local_6.sFile, _local_6.sLink);
                        break;
                    case "he":
                        if (((this._tempMC.pAV.dataLeaf.showHelm) && (!(this._tempMC.pAV.objData.eqp.he.sFile == "none"))))
                        {
                            this._tempMC.loadHelm(_local_6.sFile, _local_6.sLink);
                        };
                        break;
                    case "ba":
                        if (((this._tempMC.pAV.dataLeaf.showCloak) && (!(this._tempMC.pAV.objData.eqp.ba.sFile == "none"))))
                        {
                            this._tempMC.loadCape(_local_6.sFile, _local_6.sLink);
                        };
                        break;
                    case "co":
                        this._tempMC.loadArmor(_local_6.sFile, _local_6.sLink);
                        break;
                    case "mi":
                        this._tempMC.loadMisc(_local_6.sFile, _local_6.sLink);
                        break;
                };
            };
            if (((!(this.flashvars.strPetFile == "none")) && (this.getAchievement(2) == 0)))
            {
                this.petMC = new PetMC();
                this.petMC.mouseEnabled = (this.petMC.mouseChildren = false);
                this.petMC.pAV = this._tempMC.pAV;
                this.rootClass.world.queueLoad({
                    "strFile":(this.rootClass.getFilePath() + this.flashvars.strPetFile),
                    "callBackA":this.onLoadPetComplete,
                    "avt":this._tempMC.pAV,
                    "sES":"Pet"
                });
            };
        }

        public function onLoadPetComplete(_arg_1:Event):void
        {
            var _local_2:Class = (this.rootClass.world.getClass(this.flashvars.strPetLink) as Class);
            this.petMC.removeChildAt(1);
            this.petMC.mcChar = MovieClip(this.petMC.addChildAt(new (_local_2)(), 1));
            this.mcCharUI.mcBG.addChild(this.petMC);
            this.petMC.scale(2);
            this.petMC.turn("left");
            this.petMC.x = 50;
            this.petMC.y = -150;
            this.petMC.shadow.visible = false;
            this.mcCharUI.mcBG.setChildIndex(this.petMC, (this.mcCharUI.mcBG.numChildren - 2));
        }

        public function ioErrorHandler(_arg_1:*):void
        {
            var _local_2:Class;
            var _local_3:*;
            var _local_4:*;
            _local_2 = this.rootClass.world.getClass("ModalMC");
            _local_3 = new (_local_2)();
            _local_4 = {};
            _local_4.strBody = "Connection Error";
            _local_4.params = {};
            _local_4.glow = "red,medium";
            _local_4.btns = "mono";
            this.rootClass.stage.addChild(_local_3);
            _local_3.init(_local_4);
        }

        public function onBtCharPage(_arg_1:*):void
        {
            navigateToURL(new URLRequest(("https://account.aq.com/CharPage?id=" + this.userName)), "_blank");
        }

        public function onBtClose(_arg_1:*):void
        {
            this.cleanup();
            this.parent.removeChild(this);
        }

        private function cleanup():void
        {
            if (this.charPageLoader != null)
            {
                this.charPageLoader.removeEventListener(Event.COMPLETE, this.onCharPage);
                try
                {
                    this.charPageLoader.close();
                }
                catch(e:Error)
                {
                };
                this.charPageLoader = null;
            };
            this.btCharPage.removeEventListener(MouseEvent.CLICK, this.onBtCharPage);
            this.btClose.removeEventListener(MouseEvent.CLICK, this.onBtClose);
            this.txtClassName.removeEventListener(MouseEvent.CLICK, this.onWiki);
            this.txtWeapon.removeEventListener(MouseEvent.CLICK, this.onWiki);
            this.txtArmor.removeEventListener(MouseEvent.CLICK, this.onWiki);
            this.txtHelm.removeEventListener(MouseEvent.CLICK, this.onWiki);
            this.txtCape.removeEventListener(MouseEvent.CLICK, this.onWiki);
            this.txtPet.removeEventListener(MouseEvent.CLICK, this.onWiki);
            this.txtMisc.removeEventListener(MouseEvent.CLICK, this.onWiki);
            if (this._tempMC != null)
            {
                this._tempMC.fClose();
                this._tempMC = null;
            };
            if (this.petMC != null)
            {
                this.petMC.fClose();
                this.petMC = null;
            };
            this.rootClass = null;
        }


    }
}//package liteAssets.draw

