// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//BankPreview

package 
{
    import flash.display.MovieClip;
    import flash.filters.GlowFilter;
    import flash.display.SimpleButton;
    import flash.text.TextField;
    import liteAssets.draw.FavButton;
    import flash.display.DisplayObject;
    import flash.geom.Rectangle;
    import flash.events.Event;
    import flash.events.MouseEvent;
    import flash.display.*;
    import flash.events.*;
    import flash.text.*;
    import liteAssets.draw.*;
    import flash.filters.*;

    public class BankPreview extends MovieClip 
    {

        private static const WHITE_GLOW:GlowFilter = new GlowFilter(0xFFFFFF, 1, 8, 8, 2, 1, false, false);
        private static const PAD:int = 6;
        private static const FAV_SIZE:int = 25;
        private static const BADGE_SIZE:int = 68;
        private static const AVATAR_H:int = 120;

        public var btnDelete:SimpleButton;
        public var mcCoin:MovieClip;
        public var mcPreview:MovieClip;
        public var mcUpgrade:MovieClip;
        public var tInfo:TextField;
        private var iSel:Object;
        private var previewArgs:Object = {};
        private var rootClass:MovieClip;
        private var curItem:Object;
        private var sLinkArmor:String = "";
        private var sLinkCape:String = "";
        private var sLinkHelm:String = "";
        private var sLinkPet:String = "";
        private var sLinkWeapon:String = "";
        private var sLinkMisc:String = "";
        private var assetLoader:PreviewAssetLoader;
        private var efActive:Boolean = false;
        private var favBtn:FavButton;
        private var pw:Number = 0xFF;
        private var ph:Number = 204;

        public function BankPreview():void
        {
            this.mcCoin.visible = false;
            this.mcUpgrade.visible = false;
            this.btnDelete.addEventListener(MouseEvent.CLICK, this.onBtnDeleteClick, false, 0, true);
            this.btnDelete.addEventListener(MouseEvent.MOUSE_OVER, this.onDeleteTTOver, false, 0, true);
            this.btnDelete.addEventListener(MouseEvent.MOUSE_OUT, this.onDeleteTTOut, false, 0, true);
            this.mcCoin.addEventListener(MouseEvent.MOUSE_OVER, this.onCoinTTOver, false, 0, true);
            this.mcCoin.addEventListener(MouseEvent.MOUSE_OUT, this.onCoinTTOut, false, 0, true);
            this.mcUpgrade.addEventListener(MouseEvent.MOUSE_OVER, this.onUpgradeTTOver, false, 0, true);
            this.mcUpgrade.addEventListener(MouseEvent.MOUSE_OUT, this.onUpgradeTTOut, false, 0, true);
            this.favBtn = new FavButton(25);
        }

        private function ensureAssetLoader():void
        {
            if (this.assetLoader == null)
            {
                this.assetLoader = new PreviewAssetLoader(this.mcPreview, this.rootClass, false);
            };
        }

        private function startKillStackProcessing():void
        {
            if (!this.efActive)
            {
                this.efActive = true;
                addEventListener(Event.ENTER_FRAME, this.onEF, false, 0, true);
            };
        }

        private function stopKillStackProcessing():void
        {
            if ((((this.efActive) && (!(this.assetLoader == null))) && (!(this.assetLoader.hasKillStackItems))))
            {
                this.efActive = false;
                removeEventListener(Event.ENTER_FRAME, this.onEF);
            };
        }

        public function Open(_arg_1:Object):void
        {
            this.rootClass = MovieClip(stage.getChildAt(0));
            this.ensureAssetLoader();
            this.x = _arg_1.r.x;
            this.y = _arg_1.r.y;
            this.pw = _arg_1.r.w;
            this.ph = _arg_1.r.h;
            this.layoutBox();
            if (parent != null)
            {
                this.favBtn.x = Math.round((((x + this.pw) - FAV_SIZE) - PAD));
                this.favBtn.y = Math.round((((y + this.ph) - FAV_SIZE) - PAD));
                parent.addChild(this.favBtn);
            };
            this.iSel = _arg_1.item;
            this.fDraw();
        }

        private function layoutBox():void
        {
            var _local_1:DisplayObject;
            var _local_2:Rectangle;
            _local_1 = getChildAt(0);
            if ((_local_1 is Shape))
            {
                _local_1.width = this.pw;
                _local_1.height = this.ph;
                _local_2 = _local_1.getBounds(this);
                _local_1.x = (_local_1.x - _local_2.x);
                _local_1.y = (_local_1.y - _local_2.y);
            };
            this.fitBadge(this.mcCoin);
            this.fitBadge(this.mcUpgrade);
            this.mcPreview.x = 0;
            this.mcPreview.y = 0;
            this.tInfo.x = PAD;
            this.tInfo.width = (((this.pw - (PAD * 2)) - FAV_SIZE) - 4);
        }

        private function fitBadge(_arg_1:DisplayObject):void
        {
            var _local_2:Rectangle = _arg_1.getBounds(_arg_1);
            if (((_local_2.width <= 0) || (_local_2.height <= 0)))
            {
                return;
            };
            _arg_1.scaleX = (_arg_1.scaleY = (BADGE_SIZE / Math.max(_local_2.width, _local_2.height)));
            _local_2 = _arg_1.getBounds(this);
            _arg_1.x = (_arg_1.x + Math.round(((this.pw - PAD) - _local_2.right)));
            _arg_1.y = (_arg_1.y + Math.round((PAD - _local_2.y)));
        }

        public function fClose():void
        {
            this.btnDelete.removeEventListener(MouseEvent.CLICK, this.onBtnDeleteClick);
            this.btnDelete.removeEventListener(MouseEvent.MOUSE_OVER, this.onDeleteTTOver);
            this.btnDelete.removeEventListener(MouseEvent.MOUSE_OUT, this.onDeleteTTOut);
            this.mcCoin.removeEventListener(MouseEvent.MOUSE_OVER, this.onCoinTTOver);
            this.mcCoin.removeEventListener(MouseEvent.MOUSE_OUT, this.onCoinTTOut);
            this.mcUpgrade.removeEventListener(MouseEvent.MOUSE_OVER, this.onUpgradeTTOver);
            this.mcUpgrade.removeEventListener(MouseEvent.MOUSE_OUT, this.onUpgradeTTOut);
            if (this.efActive)
            {
                removeEventListener(Event.ENTER_FRAME, this.onEF);
                this.efActive = false;
            };
            if (this.favBtn != null)
            {
                this.favBtn.dispose();
                this.favBtn = null;
            };
            if (this.assetLoader != null)
            {
                this.assetLoader.dispose();
                this.assetLoader = null;
            };
            if (parent != null)
            {
                parent.removeChild(this);
            };
        }

        public function Show(_arg_1:Object):void
        {
            if (_arg_1 == null)
            {
                this.Hide();
                return;
            };
            this.iSel = _arg_1;
            this.fDraw();
            this.visible = true;
        }

        public function Hide():void
        {
            if (this.favBtn != null)
            {
                this.favBtn.bind(null, this.rootClass, true);
            };
            this.visible = false;
        }

        protected function fDraw():void
        {
            var _local_4:Object;
            this.btnDelete.visible = false;
            var _local_1:* = "";
            var _local_2:* = "";
            var _local_3:* = "#00CCFF";
            _local_4 = this.iSel;
            if (_local_4 != null)
            {
                this.btnDelete.visible = true;
                this.tInfo.htmlText = this.rootClass.getItemInfoStringB(_local_4);
                this.tInfo.height = (this.tInfo.textHeight + 4);
                this.tInfo.y = int(Math.max(PAD, (((this.ph - PAD) - 2) - this.tInfo.textHeight)));
                this.mcUpgrade.visible = false;
                this.mcCoin.visible = false;
                if (_local_4.bUpg == 1)
                {
                    this.mcUpgrade.visible = true;
                };
                if (_local_4.bCoins == 1)
                {
                    this.mcUpgrade.visible = false;
                    this.mcCoin.visible = true;
                };
                this.loadPreview(_local_4);
            }
            else
            {
                while (this.mcPreview.numChildren > 0)
                {
                    this.mcPreview.removeChildAt(0);
                };
                this.clearPreview();
            };
            if (this.favBtn != null)
            {
                this.favBtn.bind(_local_4, this.rootClass, true);
            };
            this.btnDelete.visible = false;
        }

        private function onBtnDeleteClick(_arg_1:Event):void
        {
            var _local_2:*;
            var _local_3:*;
            var _local_4:int;
            this.rootClass.mixer.playSound("Click");
            if (FavStore.has(this.iSel.ItemID))
            {
                FavStore.notifyLocked(this.rootClass, "discarding");
            }
            else
            {
                if (this.iSel.bEquip)
                {
                    this.rootClass.MsgBox.notify("Item is currently equipped!");
                }
                else
                {
                    _local_2 = new ModalMC();
                    _local_3 = {};
                    _local_3.params = {};
                    if ((((!(this.iSel.bCoins == null)) && (this.iSel.bCoins == 1)) && ((this.iSel.iQty > 0) || (this.iSel.sES == "ar"))))
                    {
                        _local_3.strBody = "<font color='#FF0000'><b>AC items can not be deleted!</b></font>\n\nYou may sell the item if you really want, but there is no limit on AC item storage!";
                        _local_3.btns = "mono";
                    }
                    else
                    {
                        if (this.iSel.sES == "ar")
                        {
                            _local_3.strBody = (("Are you sure you want to delete '" + this.iSel.sName) + "' and the rank associated with it?");
                        }
                        else
                        {
                            _local_3.strBody = (("Are you sure you want to delete '" + this.iSel.sName) + "'?");
                        };
                        _local_3.callback = this.deleteRequest;
                        _local_4 = ((this.iSel.iQty != null) ? this.iSel.iQty : 1);
                        if (this.iSel.sES == "ar")
                        {
                            _local_4 = 1;
                        };
                        if (_local_4 > 1)
                        {
                            _local_3.qtySel = {
                                "min":1,
                                "max":_local_4
                            };
                        };
                    };
                    _local_3.glow = "white,medium";
                    _local_3.greedy = true;
                    this.rootClass.ui.ModalStack.addChild(_local_2);
                    _local_2.init(_local_3);
                };
            };
        }

        public function deleteRequest(_arg_1:Object):void
        {
            if (_arg_1.accept)
            {
                if (_arg_1.iQty != null)
                {
                    this.rootClass.world.sendRemoveItemRequest(this.iSel, _arg_1.iQty);
                }
                else
                {
                    this.rootClass.world.sendRemoveItemRequest(this.iSel);
                };
            };
        }

        private function loadPreview(_arg_1:Object):void
        {
            this.ensureAssetLoader();
            if (_arg_1.sType.toLowerCase() != "enhancement")
            {
                if (this.curItem != _arg_1)
                {
                    this.curItem = _arg_1;
                    switch (_arg_1.sType)
                    {
                        case "House":
                            this.loadHouse(_arg_1.sFile);
                            return;
                        case "Wall Item":
                        case "Floor Item":
                            this.loadHouseItem(_arg_1.sFile, _arg_1.sLink);
                            return;
                    };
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
                        case "mi":
                            this.loadMisc(_arg_1.sFile, _arg_1.sLink);
                            break;
                        default:
                            if (((_arg_1.sType.toLowerCase() == "item") && (!(String(_arg_1.sLink).toLowerCase() == "none"))))
                            {
                                this.loadBag(_arg_1);
                            }
                            else
                            {
                                if (_arg_1.sES == "am")
                                {
                                    this.loadBag(_arg_1, true);
                                }
                                else
                                {
                                    if (((_arg_1.sType.toLowerCase() == "serveruse") || (_arg_1.sType.toLowerCase() == "clientuse")))
                                    {
                                        this.loadBag(_arg_1);
                                    }
                                    else
                                    {
                                        this.clearPreview();
                                    };
                                };
                            };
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
            this.ensureAssetLoader();
            this.assetLoader.clearPreview();
            this.startKillStackProcessing();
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
                trace(("[UI] ERR BankPreview: iidesign class: " + err.message));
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

        private function loadMisc(_arg_1:String, _arg_2:String):void
        {
            this.clearPreview();
            this.sLinkMisc = _arg_2;
            this.assetLoader.loadAsset((Game.serverFilePath + _arg_1), _arg_2, "misc", this.onLoadMiscComplete, this.onLoadError);
        }

        private function loadWeapon(_arg_1:String, _arg_2:String):void
        {
            this.clearPreview();
            this.sLinkWeapon = _arg_2;
            this.assetLoader.loadAsset((Game.serverFilePath + _arg_1), _arg_2, "weapon", this.onLoadWeaponComplete, this.onLoadError);
        }

        private function loadCape(_arg_1:String, _arg_2:String):void
        {
            this.clearPreview();
            this.sLinkCape = _arg_2;
            this.assetLoader.loadAsset((Game.serverFilePath + _arg_1), _arg_2, "cape", this.onLoadCapeComplete, this.onLoadError);
        }

        private function loadHelm(_arg_1:String, _arg_2:String):void
        {
            this.clearPreview();
            this.sLinkHelm = _arg_2;
            this.assetLoader.loadAsset((Game.serverFilePath + _arg_1), _arg_2, "helm", this.onLoadHelmComplete, this.onLoadError);
        }

        private function loadPet(_arg_1:String, _arg_2:String):void
        {
            this.clearPreview();
            this.sLinkPet = _arg_2;
            this.assetLoader.loadAsset((Game.serverFilePath + _arg_1), _arg_2, "pet", this.onLoadPetComplete, this.onLoadError);
        }

        private function loadHouse(_arg_1:String):void
        {
            this.clearPreview();
            var _local_2:String = _arg_1.substring(0, (_arg_1.length - 4));
            var _local_3:* = (("maps/" + _local_2) + "_preview.swf");
            this.previewArgs.sFile = _arg_1;
            this.assetLoader.loadAsset((Game.serverFilePath + _local_3), "", "house", this.onLoadHouseComplete, this.onLoadError);
        }

        private function onLoadHouseComplete(_arg_1:Event, _arg_2:String, _arg_3:String):void
        {
            var _local_8:*;
            var _local_4:String = this.previewArgs.sFile.substring(0, (this.previewArgs.sFile.length - 4));
            var _local_5:int = (this.previewArgs.sFile.lastIndexOf("/") + 1);
            var _local_6:* = (_local_4.substr(_local_5).split("-").join("_") + "_preview");
            var _local_7:Class = this.assetLoader.getDefinition(_local_6);
            if (_local_7 != null)
            {
                _local_8 = new (_local_7)();
                this.mcPreview.addChild(_local_8);
                this.addGlow(_local_8);
            };
        }

        private function loadArmor(_arg_1:String, _arg_2:String):void
        {
            this.clearPreview();
            this.sLinkArmor = _arg_2;
            this.assetLoader.loadAsset(((((Game.serverFilePath + "classes/") + this.rootClass.world.myAvatar.objData.strGender) + "/") + _arg_1), _arg_2, "armor", this.onLoadArmorComplete, this.onLoadError);
        }

        private function onLoadMiscComplete(e:Event, linkage:String, type:String):void
        {
            var mc:MovieClip;
            var AssetClass:Class;
            try
            {
                AssetClass = this.assetLoader.getDefinition(this.sLinkMisc);
                mc = new (AssetClass)();
            }
            catch(err:Error)
            {
                mc = e.target.content;
            };
            this.mcPreview.addChild(mc);
            this.addGlow(mc);
        }

        private function onLoadWeaponComplete(e:Event, linkage:String, type:String):void
        {
            var mc:MovieClip;
            var AssetClass:Class;
            try
            {
                AssetClass = this.assetLoader.getDefinition(this.sLinkWeapon);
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

        private function onLoadCapeComplete(_arg_1:Event, _arg_2:String, _arg_3:String):void
        {
            var _local_4:Class;
            var _local_5:*;
            try
            {
                _local_4 = this.assetLoader.getDefinition(this.sLinkCape);
                _local_5 = new (_local_4)();
                _local_5.scaleX = (_local_5.scaleY = 0.5);
                this.mcPreview.addChild(_local_5);
                this.addGlow(_local_5);
            }
            catch(e:Error)
            {
            };
        }

        private function onLoadHelmComplete(_arg_1:Event, _arg_2:String, _arg_3:String):void
        {
            var _local_4:Class;
            var _local_5:*;
            try
            {
                _local_4 = this.assetLoader.getDefinition(this.sLinkHelm);
                _local_5 = new (_local_4)();
                _local_5.scaleX = (_local_5.scaleY = 0.8);
                this.mcPreview.addChild(_local_5);
                this.addGlow(_local_5);
            }
            catch(e:Error)
            {
            };
        }

        private function onLoadArmorComplete(_arg_1:Event, _arg_2:String, _arg_3:String):void
        {
            var _local_4:* = this.mcPreview.addChild(new AvatarMC());
            _local_4.visible = false;
            _local_4.strGender = this.rootClass.world.myAvatar.objData.strGender;
            var _local_5:Avatar = new Avatar(this.rootClass);
            _local_5.isCharPage = true;
            _local_5.objData = this.rootClass.copyObj(this.rootClass.world.myAvatar.objData);
            _local_4.pAV = _local_5;
            _local_4.pAV.pMC = _local_4;
            _local_4.world = MovieClip(Game.root).world;
            _local_4.hideHPBar();
            _local_4.name = "previewMCB";
            var _local_6:Number = Math.max(1, Math.min(1.6, (((this.tInfo.y + 26) - PAD) / AVATAR_H)));
            _local_4.scaleX = (_local_4.scaleY = _local_6);
            _local_4.x = int((this.pw / 2));
            _local_4.y = int((PAD + (AVATAR_H * _local_6)));
            this.addGlow(_local_4.mcChar, false);
            _local_4.loadArmorPiecesFromDomain(this.sLinkArmor, this.assetLoader.applicationDomain);
            _local_4.visible = true;
        }

        private function onLoadPetComplete(_arg_1:Event, _arg_2:String, _arg_3:String):void
        {
            var _local_5:*;
            var _local_4:Class = this.assetLoader.getDefinition(this.sLinkPet);
            if (_local_4 != null)
            {
                _local_5 = new (_local_4)();
                _local_5.scaleX = (_local_5.scaleY = 2);
                this.mcPreview.addChild(_local_5);
                this.addGlow(_local_5);
            };
        }

        private function addGlow(_arg_1:MovieClip, _arg_2:Boolean=true):void
        {
            _arg_1.filters = [WHITE_GLOW];
            if (_arg_2)
            {
                this.repositionPreview(_arg_1);
            };
        }

        public function repositionPreview(_arg_1:MovieClip):void
        {
            var _local_3:Number;
            var _local_2:Rectangle = _arg_1.getBounds(this);
            if (((_local_2.width > 0) && (_local_2.height > 0)))
            {
                _local_3 = Math.min((((this.ph - (PAD * 2)) * 0.85) / _local_2.height), ((this.pw - (PAD * 2)) / _local_2.width), 1.5);
                _arg_1.scaleX = (_arg_1.scaleX * _local_3);
                _arg_1.scaleY = (_arg_1.scaleY * _local_3);
                _local_2 = _arg_1.getBounds(this);
            };
            _arg_1.x = (_arg_1.x - int(((_local_2.x + (_local_2.width / 2)) - (this.pw / 2))));
            _arg_1.y = (_arg_1.y - int((_local_2.y - PAD)));
        }

        private function loadHouseItem(_arg_1:String, _arg_2:String):void
        {
            this.clearPreview();
            this.previewArgs.sLink = _arg_2;
            this.assetLoader.loadAsset((Game.serverFilePath + _arg_1), _arg_2, "houseitem", this.onloadHouseItemComplete, this.onLoadError);
        }

        private function onloadHouseItemComplete(_arg_1:Event, _arg_2:String, _arg_3:String):void
        {
            var _local_5:*;
            var _local_4:Class = this.assetLoader.getDefinition(this.previewArgs.sLink);
            if (_local_4 != null)
            {
                _local_5 = new (_local_4)();
                this.mcPreview.addChild(_local_5);
                this.addGlow(_local_5);
            };
        }

        private function onLoadError(_arg_1:String):void
        {
            trace(("[Load] ERR BankPreview load: " + _arg_1));
        }

        private function onDeleteTTOver(_arg_1:MouseEvent):void
        {
            this.rootClass.ui.ToolTip.openWith({"str":"Delete item"});
        }

        private function onDeleteTTOut(_arg_1:MouseEvent):void
        {
            this.rootClass.ui.ToolTip.close();
        }

        private function onCoinTTOver(_arg_1:MouseEvent):void
        {
            this.rootClass.ui.ToolTip.openWith({"str":"This item requires Adventure Coins to purchase."});
        }

        private function onCoinTTOut(_arg_1:MouseEvent):void
        {
            this.rootClass.ui.ToolTip.close();
        }

        private function onUpgradeTTOver(_arg_1:MouseEvent):void
        {
            this.rootClass.ui.ToolTip.openWith({"str":"This item is exclusive to upgraded members."});
        }

        private function onUpgradeTTOut(_arg_1:MouseEvent):void
        {
            this.rootClass.ui.ToolTip.close();
        }

        private function onEF(_arg_1:Event):void
        {
            if (this.assetLoader != null)
            {
                this.assetLoader.processKillStack();
                this.stopKillStackProcessing();
            };
        }


    }
}//package 

