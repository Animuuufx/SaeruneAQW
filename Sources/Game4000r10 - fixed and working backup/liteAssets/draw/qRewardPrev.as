// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.draw.qRewardPrev

package liteAssets.draw
{
    import flash.display.MovieClip;
    import flash.system.ApplicationDomain;
    import types.AirLoader;
    import flash.system.LoaderContext;
    import flash.events.MouseEvent;
    import flash.events.Event;
    import flash.geom.Rectangle;
    import flash.display.Loader;
    import flash.display.*;
    import flash.events.*;
    import flash.system.*;
    import flash.text.*;
    import flash.net.*;
    import types.*;
    import flash.filters.*;

    public class qRewardPrev extends MovieClip 
    {

        public var cnt:MovieClip;
        public var world:MovieClip;
        public var rootClass:MovieClip;
        public var qData:Object = null;
        internal var qMode:String = null;
        internal var choiceID:int = -1;
        internal var isOpen:Boolean = false;
        internal var mc:MovieClip;
        internal var mDown:Boolean = false;
        internal var hRun:int = 0;
        internal var dRun:int = 0;
        internal var mbY:int = 0;
        internal var mhY:int = 0;
        internal var mbD:int = 0;
        internal var qly:int = 70;
        internal var qdy:int = 58;
        internal var qla:Array = [];
        internal var qlb:Array = [];
        public var qIDs:Array = [];
        public var sIDs:Array = [];
        public var tIDs:Array = [];
        private var previewArgs:Object = {};
        private var curItem:Object;
        private var sLinkArmor:String = "";
        private var sLinkCape:String = "";
        private var sLinkHelm:String = "";
        private var sLinkPet:String = "";
        private var sLinkWeapon:String = "";
        private var sLinkMisc:String = "";
        private var pLoaderD:ApplicationDomain = AirLoader.trust(new ApplicationDomain(ApplicationDomain.currentDomain));
        private var pLoaderC:LoaderContext = new LoaderContext(false, pLoaderD);
        private var loaderStack:Array = [];
        private var killStack:Array = [];
        internal var mcPreview:MovieClip;
        internal var rItem:Object;

        public function qRewardPrev(_arg_1:Object):void
        {
            addFrameScript(6, this.frame7, 11, this.frame12, 15, this.frame16);
            this.rItem = _arg_1;
            this.mc = MovieClip(this);
            this.mc.name = "qRewardPrev";
            this.mc.x = (377.1 - 5);
            this.mc.y = 65;
            this.mc.cnt.bg.btnClose.addEventListener(MouseEvent.CLICK, this.xClick);
        }

        public function tryClick(_arg_1:MouseEvent):void
        {
            this.rootClass.xTryMe(this.rItem);
            this.fClose();
        }

        public function isDropPreview():void
        {
            this.mc.x = (this.mc.x - 75);
        }

        public function open():*
        {
            this.rootClass = MovieClip(this.stage.getChildAt(0));
            this.world = this.rootClass.world;
            this.mc = MovieClip(this);
            this.mc.cnt.bg.fx.visible = false;
            if (this.rootClass.isDialoqueUp())
            {
                this.mc.cnt.bg.fx.visible = true;
            };
            if (!this.isOpen)
            {
                this.isOpen = true;
                this.mc.cnt.gotoAndPlay("intro");
            }
            else
            {
                this.isOpen = false;
                this.fClose();
            };
            switch (this.rItem.sES)
            {
                case "Weapon":
                case "he":
                case "ba":
                case "pe":
                case "ar":
                case "co":
                case "mi":
                    if (this.rItem.bUpg == 1)
                    {
                        if (!this.world.myAvatar.isUpgraded())
                        {
                            this.mc.cnt.bg.btnTry.visible = false;
                            break;
                        };
                    };
                    this.mc.cnt.bg.btnTry.visible = true;
                    break;
                case "ho":
                case "hi":
                default:
                    this.mc.cnt.bg.btnTry.visible = false;
            };
            this.mc.cnt.bg.btnPin.visible = false;
            this.mc.cnt.bg.btnWiki.visible = true;
            if (this.mc.cnt.bg.btnTry.visible)
            {
                this.mc.cnt.bg.btnWiki.y = 57.3;
            };
            this.mc.cnt.bg.btnWiki.addEventListener(MouseEvent.CLICK, this.onWikiClick, false, 0, true);
            this.mc.cnt.bg.btnTry.addEventListener(MouseEvent.CLICK, this.tryClick, false, 0, true);
        }

        public function onWikiClick(_arg_1:MouseEvent):void
        {
            navigateToURL(new URLRequest(("http://aqwwiki.wikidot.com/" + this.rItem.sName)), "_blank");
        }

        public function showQuestList():*
        {
            this.buildReward();
            this.mc.cnt.strTitle.x = 53;
            this.mc.cnt.strTitle.width = 0x0100;
            this.mc.cnt.strTitle.htmlText = this.rItem.sName;
            this.mc.cnt.strTitle.mouseEnabled = false;
            this.mc.cnt.qList.visible = true;
            this.mc.cnt.qList.mHi.visible = false;
            this.mc.cnt.mouseChildren = true;
            this.mcPreview.mouseEnabled = (this.mcPreview.mouseChildren = false);
        }

        private function buildReward():*
        {
            this.mcPreview = this.mc.cnt.qList;
            var _local_1:* = this.mc.cnt.scr;
            var _local_2:* = this.mc.cnt.bMask;
            _local_1.visible = false;
            while (this.mcPreview.numChildren > 0)
            {
                this.mcPreview.removeChildAt(0);
            };
            this.loadPreview(this.rItem);
        }

        private function loadPreview(_arg_1:Object):void
        {
            if (_arg_1.sType.toLowerCase() != "enhancement")
            {
                if (this.curItem != _arg_1)
                {
                    this.curItem = _arg_1;
                    switch (_arg_1.sES)
                    {
                        case "Weapon":
                            this.loadWeapon(_arg_1.sFile, _arg_1.sLink);
                            break;
                        case "he":
                            this.loadHelm(_arg_1.sFile, _arg_1.sLink);
                            break;
                        case "ba":
                            this.loadCape(_arg_1.sFile, _arg_1.sLink);
                            break;
                        case "pe":
                            this.loadPet(_arg_1.sFile, _arg_1.sLink);
                            break;
                        case "ar":
                        case "co":
                            this.loadArmor(_arg_1.sFile, _arg_1.sLink);
                            break;
                        case "ho":
                            this.loadHouse(_arg_1.sFile);
                            break;
                        case "hi":
                            this.loadHouseItem(_arg_1.sFile, _arg_1.sLink);
                            break;
                        case "mi":
                            this.loadMisc(_arg_1.sFile, _arg_1.sLink);
                            break;
                        default:
                            this.loadBag(_arg_1);
                    };
                };
            }
            else
            {
                this.loadEnhancement(_arg_1);
            };
        }

        private function clearPreview():void
        {
            var _local_3:int;
            this.clearLoaderStack();
            var _local_1:Boolean = true;
            var _local_2:int;
            while (_local_2 < this.mcPreview.numChildren)
            {
                _local_1 = true;
                if (("fClose" in MovieClip(this.mcPreview.getChildAt(_local_2))))
                {
                    this.rootClass.recursiveStop(MovieClip(this.mcPreview.getChildAt(_local_2)));
                    _local_3 = 0;
                    while (_local_3 < this.killStack.length)
                    {
                        if (this.killStack[_local_3].mc == this.mcPreview.getChildAt(_local_2))
                        {
                            _local_1 = false;
                        };
                        _local_3++;
                    };
                    if (_local_1)
                    {
                        this.killStack.push({
                            "c":0,
                            "mc":this.mcPreview.getChildAt(_local_2)
                        });
                    };
                }
                else
                {
                    this.mcPreview.removeChildAt(_local_2);
                    _local_2--;
                };
                _local_2++;
            };
            this.curItem = null;
        }

        private function loadEnhancement(item:*):void
        {
            var mc:MovieClip;
            var AssetClass:Class;
            this.clearPreview();
            try
            {
                AssetClass = (this.rootClass.world.getClass("iidesign") as Class);
                mc = new (AssetClass)();
            }
            catch(err:Error)
            {
                trace(("[UI] ERR qRewardPrev: iidesign class: " + err.message));
            };
            mc.scaleX = (mc.scaleY = 3);
            this.mcPreview.addChild(mc);
            this.addGlow(mc);
        }

        private function loadBag(_arg_1:*, _arg_2:Boolean=false):void
        {
            var _local_3:MovieClip;
            this.clearPreview();
            var _local_4:Class = (this.rootClass.world.getClass("iibag") as Class);
            if (((_arg_2) || ((((_arg_1 == null) || (!("sFile" in _arg_1))) || (String(_arg_1.sFile).length < 1)) || (this.rootClass.world.getClass(_arg_1.sFile) == null))))
            {
                _local_4 = (this.rootClass.world.getClass(_arg_1.sIcon) as Class);
            }
            else
            {
                if (((((!(_arg_1 == null)) && ("sFile" in _arg_1)) && (String(_arg_1.sFile).length > 0)) && (!(this.rootClass.world.getClass(_arg_1.sFile) == null))))
                {
                    _local_4 = (this.rootClass.world.getClass(_arg_1.sFile) as Class);
                };
            };
            try
            {
                _local_3 = new (_local_4)();
                _local_3.scaleX = (_local_3.scaleY = 3);
                this.mcPreview.addChild(_local_3);
                this.addGlow(_local_3);
            }
            catch(e:Error)
            {
            };
        }

        private function loadWeapon(_arg_1:*, _arg_2:*):void
        {
            this.clearPreview();
            this.sLinkWeapon = _arg_2;
            var _local_3:* = new AirLoader();
            _local_3.load(new URLRequest(Game.vurl((Game.serverFilePath + _arg_1))), this.pLoaderC);
            _local_3.contentLoaderInfo.addEventListener(Event.INIT, this.onLoadWeaponComplete, false, 0, true);
            this.addToLoaderStack(_local_3);
        }

        private function loadCape(_arg_1:*, _arg_2:*):void
        {
            this.clearPreview();
            this.sLinkCape = _arg_2;
            var _local_3:* = new AirLoader();
            _local_3.load(new URLRequest(Game.vurl((Game.serverFilePath + _arg_1))), this.pLoaderC);
            _local_3.contentLoaderInfo.addEventListener(Event.COMPLETE, this.onLoadCapeComplete, false, 0, true);
            this.addToLoaderStack(_local_3);
        }

        private function loadHelm(_arg_1:*, _arg_2:*):void
        {
            this.clearPreview();
            this.sLinkHelm = _arg_2;
            var _local_3:* = new AirLoader();
            _local_3.load(new URLRequest(Game.vurl((Game.serverFilePath + _arg_1))), this.pLoaderC);
            _local_3.contentLoaderInfo.addEventListener(Event.COMPLETE, this.onLoadHelmComplete, false, 0, true);
            this.addToLoaderStack(_local_3);
        }

        private function loadPet(_arg_1:*, _arg_2:*):void
        {
            this.clearPreview();
            this.sLinkPet = _arg_2;
            var _local_3:* = new AirLoader();
            _local_3.load(new URLRequest(Game.vurl((Game.serverFilePath + _arg_1))), this.pLoaderC);
            _local_3.contentLoaderInfo.addEventListener(Event.COMPLETE, this.onLoadPetComplete, false, 0, true);
            this.addToLoaderStack(_local_3);
        }

        private function loadMisc(_arg_1:*, _arg_2:*):void
        {
            this.clearPreview();
            this.sLinkMisc = _arg_2;
            var _local_3:* = new AirLoader();
            _local_3.load(new URLRequest(Game.vurl((Game.serverFilePath + _arg_1))), this.pLoaderC);
            _local_3.contentLoaderInfo.addEventListener(Event.INIT, this.onLoadMiscComplete, false, 0, true);
            this.addToLoaderStack(_local_3);
        }

        private function onLoadMiscComplete(e:Event):void
        {
            var mc:MovieClip;
            var AssetClass:Class;
            this.removeFromLoaderStack(e.target);
            try
            {
                AssetClass = (this.pLoaderD.getDefinition(this.sLinkMisc) as Class);
                mc = new (AssetClass)();
            }
            catch(err:Error)
            {
                mc = e.target.content;
            };
            if (mc == null)
            {
                return;
            };
            this.mcPreview.addChild(mc);
            this.addGlow(mc);
        }

        private function loadHouse(_arg_1:*):void
        {
            var _local_2:*;
            var _local_3:*;
            try
            {
                this.clearPreview();
                _local_2 = (("maps/" + this.curItem.sFile.substr(0, -4)) + "_preview.swf");
                _local_3 = new AirLoader();
                _local_3.load(new URLRequest(Game.vurl((Game.serverFilePath + _local_2))), this.pLoaderC);
                _local_3.contentLoaderInfo.addEventListener(Event.COMPLETE, this.onLoadHouseComplete, false, 0, true);
                this.addToLoaderStack(_local_3);
            }
            catch(e)
            {
            };
        }

        private function onLoadHouseComplete(_arg_1:Event):void
        {
            this.removeFromLoaderStack(_arg_1.target);
            var _local_2:* = (this.curItem.sFile.substr(0, -4).substr((this.curItem.sFile.lastIndexOf("/") + 1)).split("-").join("_") + "_preview");
            if (!this.pLoaderD.hasDefinition(_local_2))
            {
                trace(((("[Load] ERR missing linkage " + _local_2) + " ") + this.curItem.sFile));
                return;
            };
            var _local_3:Class = (this.pLoaderD.getDefinition(_local_2) as Class);
            var _local_4:* = new (_local_3)();
            _local_4.x = 150;
            _local_4.y = 200;
            this.mcPreview.addChild(_local_4);
            this.addGlow(_local_4);
        }

        private function loadArmor(_arg_1:*, _arg_2:*):void
        {
            this.clearPreview();
            this.sLinkArmor = _arg_2;
            var _local_3:* = new AirLoader();
            _local_3.load(new URLRequest(Game.vurl(((((Game.serverFilePath + "classes/") + this.rootClass.world.myAvatar.objData.strGender) + "/") + _arg_1))), this.pLoaderC);
            _local_3.contentLoaderInfo.addEventListener(Event.INIT, this.onLoadArmorComplete, false, 0, true);
            this.addToLoaderStack(_local_3);
        }

        private function onLoadWeaponComplete(e:Event):void
        {
            var mc:MovieClip;
            var AssetClass:Class;
            this.removeFromLoaderStack(e.target);
            try
            {
                AssetClass = (this.pLoaderD.getDefinition(this.sLinkWeapon) as Class);
                mc = new (AssetClass)();
            }
            catch(err:Error)
            {
                mc = e.target.content;
            };
            mc.scaleX = (mc.scaleY = 0.3);
            this.mcPreview.addChild(mc);
            this.addGlow(mc);
        }

        private function onLoadCapeComplete(_arg_1:Event):void
        {
            var _local_2:Class;
            var _local_3:*;
            this.removeFromLoaderStack(_arg_1.target);
            try
            {
                _local_2 = (this.pLoaderD.getDefinition(this.sLinkCape) as Class);
                _local_3 = new (_local_2)();
                _local_3.scaleX = (_local_3.scaleY = 0.5);
                this.mcPreview.addChild(_local_3);
                this.addGlow(_local_3);
            }
            catch(e:Error)
            {
            };
        }

        private function onLoadHelmComplete(_arg_1:Event):void
        {
            var _local_2:Class;
            var _local_3:*;
            var _local_4:Class;
            var _local_5:*;
            this.removeFromLoaderStack(_arg_1.target);
            try
            {
                _local_2 = (this.pLoaderD.getDefinition(this.sLinkHelm) as Class);
                _local_3 = new (_local_2)();
                _local_3.scaleX = (_local_3.scaleY = 0.8);
                this.mcPreview.addChild(_local_3);
                try
                {
                    _local_4 = (this.pLoaderD.getDefinition((this.sLinkHelm + "_backhair")) as Class);
                    if (_local_4 != null)
                    {
                        _local_5 = new (_local_4)();
                        _local_5.x = (_local_3.getChildAt(0).x + 1);
                        _local_5.y = (_local_3.getChildAt(0).y - 28);
                        _local_5.scaleX = (_local_5.scaleY = 3.2);
                        _local_3.addChild(_local_5);
                        _local_3.setChildIndex(_local_5, 0);
                    };
                }
                catch(e0:Error)
                {
                };
                this.addGlow(_local_3);
            }
            catch(e:Error)
            {
            };
        }

        private function onLoadArmorComplete(_arg_1:Event):void
        {
            this.removeFromLoaderStack(_arg_1.target);
            var _local_2:* = this.mcPreview.addChild(new AvatarMC());
            _local_2.visible = false;
            _local_2.strGender = this.rootClass.world.myAvatar.objData.strGender;
            _local_2.pAV = this.rootClass.world.myAvatar;
            _local_2.world = MovieClip(Game.root).world;
            _local_2.hideHPBar();
            _local_2.name = "previewMCB";
            this.addGlow(_local_2.mcChar, false);
            _local_2.loadArmorPiecesFromDomain(this.sLinkArmor, this.pLoaderD);
            _local_2.visible = true;
            _local_2.scaleX = (_local_2.scaleX * 2);
            _local_2.scaleY = (_local_2.scaleY * 2);
            _local_2.x = 150;
            _local_2.y = 250;
        }

        private function onLoadPetComplete(_arg_1:Event):void
        {
            this.removeFromLoaderStack(_arg_1.target);
            if (((this.sLinkPet == null) || (!(this.pLoaderD.hasDefinition(this.sLinkPet)))))
            {
                if (this.sLinkPet != null)
                {
                    trace((("[Load] ERR missing linkage " + this.sLinkPet) + " onLoadPetComplete"));
                };
                return;
            };
            var _local_2:Class = (this.pLoaderD.getDefinition(this.sLinkPet) as Class);
            var _local_3:* = new (_local_2)();
            _local_3.scaleX = (_local_3.scaleY = 2);
            this.mcPreview.addChild(_local_3);
            this.addGlow(_local_3);
        }

        private function addGlow(_arg_1:MovieClip, _arg_2:Boolean=true):void
        {
            var _local_3:* = new GlowFilter(0xFFFFFF, 1, 8, 8, 2, 1, false, false);
            _arg_1.filters = [_local_3];
            _arg_1.mouseEnabled = (_arg_1.mouseChildren = false);
            if (_arg_2)
            {
                this.repositionPreview(_arg_1);
            };
        }

        public function repositionPreview(_arg_1:MovieClip):void
        {
            var _local_2:Rectangle = _arg_1.getBounds(this.mc.cnt.bMask);
            if (_local_2.height > 175)
            {
                _arg_1.scaleX = (_arg_1.scaleX * (175 / _local_2.height));
                _arg_1.scaleY = (_arg_1.scaleY * (175 / _local_2.height));
            };
            _arg_1.x = (_arg_1.x - int(((_arg_1.getBounds(this.mc.cnt.bMask).x + (_arg_1.getBounds(this.mc.cnt.bMask).width / 2)) - (this.mc.cnt.bMask.width / 2))));
            _arg_1.y = (_arg_1.y - int(((_arg_1.getBounds(this.mc.cnt.bMask).y + (_arg_1.getBounds(this.mc.cnt.bMask).height / 2)) - (this.mc.cnt.bMask.height / 2))));
        }

        private function loadHouseItem(_arg_1:*, _arg_2:*):void
        {
            this.clearPreview();
            var _local_3:* = new AirLoader();
            this.previewArgs.sLink = _arg_2;
            _local_3.load(new URLRequest(Game.vurl((Game.serverFilePath + _arg_1))), this.pLoaderC);
            _local_3.contentLoaderInfo.addEventListener(Event.COMPLETE, this.onloadHouseItemComplete, false, 0, true);
            this.addToLoaderStack(_local_3);
        }

        private function onloadHouseItemComplete(_arg_1:Event):void
        {
            this.removeFromLoaderStack(_arg_1.target);
            if (((this.previewArgs.sLink == null) || (!(this.pLoaderD.hasDefinition(this.previewArgs.sLink)))))
            {
                if (this.previewArgs.sLink != null)
                {
                    trace((("[Load] ERR missing linkage " + this.previewArgs.sLink) + " onloadHouseItemComplete"));
                };
                return;
            };
            var _local_2:Class = (this.pLoaderD.getDefinition(this.previewArgs.sLink) as Class);
            var _local_3:* = new (_local_2)();
            this.mcPreview.addChild(_local_3);
            this.addGlow(_local_3);
        }

        private function addToLoaderStack(_arg_1:Loader):void
        {
            this.clearLoaderStack();
            this.loaderStack.push(_arg_1);
        }

        private function removeFromLoaderStack(_arg_1:Object):void
        {
            var _local_2:Loader;
            for each (_local_2 in this.loaderStack)
            {
                if (_local_2.contentLoaderInfo == _arg_1)
                {
                    this.loaderStack.splice(this.loaderStack.indexOf(_local_2), 1);
                };
            };
        }

        private function clearLoaderStack():void
        {
            var _local_1:Loader;
            while (this.loaderStack.length > 0)
            {
                _local_1 = this.loaderStack.shift();
                try
                {
                    _local_1.removeEventListener(Event.INIT, this.onLoadWeaponComplete);
                    _local_1.removeEventListener(Event.INIT, this.onLoadArmorComplete);
                    _local_1.removeEventListener(Event.INIT, this.onLoadMiscComplete);
                    _local_1.removeEventListener(Event.COMPLETE, this.onLoadCapeComplete);
                    _local_1.removeEventListener(Event.COMPLETE, this.onLoadHelmComplete);
                    _local_1.removeEventListener(Event.COMPLETE, this.onLoadPetComplete);
                    _local_1.removeEventListener(Event.COMPLETE, this.onLoadHouseComplete);
                    _local_1.removeEventListener(Event.COMPLETE, this.onloadHouseItemComplete);
                    _local_1.close();
                }
                catch(e:Error)
                {
                };
            };
        }

        private function onEF(_arg_1:Event):void
        {
            var _local_2:int;
            while (_local_2 < this.killStack.length)
            {
                if (this.killStack[_local_2].c++ > 2)
                {
                    this.mcPreview.removeChild(this.killStack[_local_2].mc);
                    this.killStack.splice(_local_2, 1);
                    _local_2--;
                };
                _local_2++;
            };
        }

        private function xClick(_arg_1:MouseEvent):*
        {
            this.fClose();
        }

        public function fClose():void
        {
            this.mc.cnt.bg.btnClose.removeEventListener(MouseEvent.CLICK, this.xClick);
            this.mc.cnt.bg.btnTry.removeEventListener(MouseEvent.CLICK, this.tryClick);
            stage.focus = stage;
            this.mc.parent.removeChild(this.mc);
        }

        private function setCT(_arg_1:*, _arg_2:*):*
        {
            var _local_3:* = _arg_1.transform.colorTransform;
            _local_3.color = _arg_2;
            _arg_1.transform.colorTransform = _local_3;
        }

        internal function frame7():*
        {
            stop();
        }

        internal function frame12():*
        {
        }

        internal function frame16():*
        {
            this.fClose();
        }


    }
}//package liteAssets.draw

