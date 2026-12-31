// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//LPFFrameItemPreview

package 
{
    import flash.filters.GlowFilter;
    import flash.display.SimpleButton;
    import flash.display.MovieClip;
    import flash.text.TextField;
    import liteAssets.draw.FavButton;
    import flash.events.MouseEvent;
    import flash.events.Event;
    import flash.geom.Rectangle;
    import flash.display.*;
    import flash.events.*;
    import flash.text.*;
    import flash.net.*;
    import liteAssets.draw.*;
    import flash.filters.*;

    public class LPFFrameItemPreview extends LPFFrame 
    {

        private static const WHITE_GLOW:GlowFilter = new GlowFilter(0xFFFFFF, 1, 8, 8, 2, 1, false, false);

        public var btnDelete:SimpleButton;
        public var btnFGender:SimpleButton;
        public var btnMGender:SimpleButton;
        public var btnTry:SimpleButton;
        public var btnWiki:SimpleButton;
        public var mcCoin:MovieClip;
        public var mcPreview:MovieClip;
        public var mcUpgrade:MovieClip;
        public var tInfo:TextField;
        protected var iSel:Object;
        private var previewArgs:Object = {};
        protected var rootClass:MovieClip;
        protected var curItem:Object;
        private var sLinkArmor:String = "";
        private var sLinkCape:String = "";
        private var sLinkHelm:String = "";
        private var sLinkPet:String = "";
        private var sLinkWeapon:String = "";
        private var sLinkMisc:String = "";
        private var assetLoader:PreviewAssetLoader;
        private var efActive:Boolean = false;
        private var favBtn:FavButton;
        private var favPitch:Number = 26;
        internal var preventSpam:Boolean;

        public function LPFFrameItemPreview():void
        {
            this.mcCoin.visible = false;
            this.mcUpgrade.visible = false;
            this.btnTry.visible = false;
            this.btnFGender.visible = false;
            this.btnMGender.visible = false;
            this.btnWiki.visible = false;
            this.btnTry.addEventListener(MouseEvent.CLICK, this.onBtnTryClick, false, 0, true);
            this.btnTry.addEventListener(MouseEvent.MOUSE_OVER, this.onTryTTOver, false, 0, true);
            this.btnTry.addEventListener(MouseEvent.MOUSE_OUT, this.onTryTTOut, false, 0, true);
            this.btnMGender.addEventListener(MouseEvent.CLICK, this.onBtnGender, false, 0, true);
            this.btnMGender.addEventListener(MouseEvent.MOUSE_OVER, this.onGenderTTOver, false, 0, true);
            this.btnMGender.addEventListener(MouseEvent.MOUSE_OUT, this.onGenderTTOut, false, 0, true);
            this.btnFGender.addEventListener(MouseEvent.CLICK, this.onBtnGender, false, 0, true);
            this.btnFGender.addEventListener(MouseEvent.MOUSE_OVER, this.onGenderTTOver, false, 0, true);
            this.btnFGender.addEventListener(MouseEvent.MOUSE_OUT, this.onGenderTTOut, false, 0, true);
            this.btnWiki.addEventListener(MouseEvent.CLICK, this.onBtnWiki, false, 0, true);
            this.btnWiki.addEventListener(MouseEvent.MOUSE_OVER, this.onWikiTTOver, false, 0, true);
            this.btnWiki.addEventListener(MouseEvent.MOUSE_OUT, this.onWikiTTOut, false, 0, true);
            this.btnDelete.addEventListener(MouseEvent.CLICK, this.onBtnDeleteClick, false, 0, true);
            this.btnDelete.addEventListener(MouseEvent.MOUSE_OVER, this.onDeleteTTOver, false, 0, true);
            this.btnDelete.addEventListener(MouseEvent.MOUSE_OUT, this.onDeleteTTOut, false, 0, true);
            this.mcCoin.addEventListener(MouseEvent.MOUSE_OVER, this.onCoinTTOver, false, 0, true);
            this.mcCoin.addEventListener(MouseEvent.MOUSE_OUT, this.onCoinTTOut, false, 0, true);
            this.mcUpgrade.addEventListener(MouseEvent.MOUSE_OVER, this.onUpgradeTTOver, false, 0, true);
            this.mcUpgrade.addEventListener(MouseEvent.MOUSE_OUT, this.onUpgradeTTOut, false, 0, true);
            this.favPitch = (this.btnDelete.y - this.btnMGender.y);
            this.favBtn = new FavButton(25);
            this.favBtn.x = this.btnWiki.x;
            addChild(this.favBtn);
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

        override public function fOpen(_arg_1:Object):void
        {
            this.rootClass = MovieClip(stage.getChildAt(0));
            this.ensureAssetLoader();
            positionBy(_arg_1.r);
            if (("eventTypes" in _arg_1))
            {
                eventTypes = _arg_1.eventTypes;
            };
            this.fDraw();
            getLayout().registerForEvents(this, eventTypes);
        }

        override public function fClose():void
        {
            this.btnWiki.removeEventListener(MouseEvent.CLICK, this.onBtnWiki);
            this.btnWiki.removeEventListener(MouseEvent.MOUSE_OVER, this.onWikiTTOver);
            this.btnWiki.removeEventListener(MouseEvent.MOUSE_OUT, this.onWikiTTOut);
            this.btnTry.removeEventListener(MouseEvent.CLICK, this.onBtnTryClick);
            this.btnTry.removeEventListener(MouseEvent.MOUSE_OVER, this.onTryTTOver);
            this.btnTry.removeEventListener(MouseEvent.MOUSE_OUT, this.onTryTTOut);
            this.btnMGender.removeEventListener(MouseEvent.CLICK, this.onBtnGender);
            this.btnMGender.removeEventListener(MouseEvent.MOUSE_OVER, this.onGenderTTOver);
            this.btnMGender.removeEventListener(MouseEvent.MOUSE_OUT, this.onGenderTTOut);
            this.btnFGender.removeEventListener(MouseEvent.CLICK, this.onBtnGender);
            this.btnFGender.removeEventListener(MouseEvent.MOUSE_OVER, this.onGenderTTOver);
            this.btnFGender.removeEventListener(MouseEvent.MOUSE_OUT, this.onGenderTTOut);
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
            getLayout().unregisterFrame(this);
            if (parent != null)
            {
                parent.removeChild(this);
            };
        }

        protected function onBtnTryClick(_arg_1:MouseEvent):void
        {
            if (!this.iSel)
            {
                return;
            };
            this.rootClass.xTryMe(this.iSel);
            if (this.rootClass.ui.mcPopup.currentLabel == "MergeShop")
            {
                this.rootClass.ui.mcPopup.getChildByName("mcShop").fClose();
            }
            else
            {
                this.rootClass.ui.mcPopup.getChildByName("mcShop").previewPanel.visible = false;
            };
            this.rootClass.ui.ToolTip.close();
        }

        protected function onBtnWiki(_arg_1:MouseEvent):void
        {
            if (!this.iSel)
            {
                return;
            };
            navigateToURL(new URLRequest(("http://aqwwiki.wikidot.com/" + this.iSel.sName)), "_blank");
        }

        protected function onBtnGender(_arg_1:MouseEvent):void
        {
            if (((this.preventSpam) || (!(this.iSel))))
            {
                return;
            };
            this.clearPreview();
            var _local_2:String = ((_arg_1.currentTarget.name == "btnMGender") ? "F" : "M");
            this.btnMGender.visible = (_local_2 == "M");
            this.btnFGender.visible = (_local_2 == "F");
            this.sLinkArmor = this.iSel.sLink;
            this.ensureAssetLoader();
            this.assetLoader.loadAsset(((((Game.serverFilePath + "classes/") + _local_2) + "/") + this.iSel.sFile), this.iSel.sLink, "armor", this.onLoadArmorComplete, this.onLoadError);
            this.preventSpam = true;
        }

        protected function fDraw():void
        {
            this.btnDelete.visible = false;
            var _local_1:* = "";
            var _local_2:* = "";
            var _local_3:* = "#00CCFF";
            var _local_4:Object = this.iSel;
            var _local_5:Boolean = (((((((!(_local_4 == null)) && (int(_local_4.bSilhouette) == 1)) && (!(getLayout().sMode == "shopSell"))) && (!(this.rootClass.world.shopinfo == null))) && (!(this.rootClass.world.shopinfo.items == null))) && (this.rootClass.world.shopinfo.items.indexOf(_local_4) > -1)) && (InvCat.isQuestLocked(_local_4, this.rootClass.world)));
            this.mcPreview.transform.colorTransform = ((_local_5) ? LPFElementInvAQRow.SILHOUETTE_PREVIEW_CT : LPFElementInvAQRow.IDENTITY_CT);
            if (_local_4 != null)
            {
                this.btnDelete.visible = true;
                this.tInfo.htmlText = this.rootClass.getItemInfoStringB(_local_4);
                this.tInfo.y = ((this.tInfo.textHeight >= 109.8) ? int((((this.btnDelete.y + this.btnDelete.height) - this.tInfo.height) + 10)) : int((((this.btnDelete.y + this.btnDelete.height) - this.tInfo.textHeight) - 3)));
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
                this.tInfo.htmlText = "Please select an item to preview.";
                while (this.mcPreview.numChildren > 0)
                {
                    this.mcPreview.removeChildAt(0);
                };
                this.clearPreview();
            };
            this.btnDelete.visible = true;
            if (getLayout().sMode.toLowerCase().indexOf("shop") > -1)
            {
                this.btnDelete.visible = false;
            };
            if (this.favBtn != null)
            {
                this.favBtn.bind(_local_4, this.rootClass, false);
            };
            if (_local_4 != null)
            {
                if (((!(this.btnDelete.visible)) && (!(_local_4.sType == "Enhancement"))))
                {
                    switch (_local_4.sES)
                    {
                        case "Weapon":
                        case "he":
                        case "ba":
                        case "pe":
                        case "ar":
                        case "co":
                        case "mi":
                            if (_local_4.bUpg == 1)
                            {
                                if (!this.rootClass.world.myAvatar.isUpgraded())
                                {
                                    this.btnTry.visible = false;
                                    break;
                                };
                            };
                            this.btnTry.visible = true;
                            break;
                        case "ho":
                        case "hi":
                        default:
                            this.btnTry.visible = false;
                    };
                };
                if (_local_5)
                {
                    this.btnTry.visible = false;
                };
                if (_local_4.sType != "Enhancement")
                {
                    switch (_local_4.sES)
                    {
                        case "ar":
                        case "co":
                            if (this.rootClass.world.myAvatar.objData.strGender == "M")
                            {
                                this.btnFGender.visible = false;
                                this.btnMGender.visible = true;
                            }
                            else
                            {
                                this.btnFGender.visible = true;
                                this.btnMGender.visible = false;
                            };
                            break;
                        default:
                            this.btnFGender.visible = false;
                            this.btnMGender.visible = false;
                    };
                };
                if (((!(this.btnFGender.visible)) && (!(this.btnMGender.visible))))
                {
                    this.btnWiki.y = this.btnMGender.y;
                }
                else
                {
                    this.btnWiki.y = 121;
                };
                if (((!(this.btnTry.visible)) && (!(this.btnDelete.visible))))
                {
                    this.btnWiki.y = this.btnTry.y;
                };
                this.btnWiki.visible = true;
            };
            if (this.favBtn != null)
            {
                this.favBtn.x = this.btnWiki.x;
                this.favBtn.y = (this.btnWiki.y - this.favPitch);
            };
        }

        override public function notify(_arg_1:Object):void
        {
            this.iSel = null;
            if (_arg_1.fData.eSel != null)
            {
                this.iSel = _arg_1.fData.eSel;
            };
            if (_arg_1.fData.iSel != null)
            {
                this.iSel = _arg_1.fData.iSel;
            };
            this.fDraw();
        }

        protected function onBtnDeleteClick(_arg_1:Event):void
        {
            var _local_2:*;
            var _local_3:*;
            var _local_4:int;
            var _local_5:int;
            this.rootClass.mixer.playSound("Click");
            if (FavStore.has(this.iSel.ItemID))
            {
                FavStore.notifyLocked(this.rootClass, "discarding");
            }
            else
            {
                if (((((this.iSel.bEquip) && (!(this.iSel.sType == "Wall Item"))) && (!(this.iSel.sType == "Floor Item"))) || (this.iSel.bEquip >= this.iSel.iQty)))
                {
                    if (((this.iSel.sType == "Wall Item") || (this.iSel.sType == "Floor Item")))
                    {
                        this.rootClass.MsgBox.notify("Item is currently placed in your house!");
                    }
                    else
                    {
                        this.rootClass.MsgBox.notify("Item is currently equipped!");
                    };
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
                            if (((this.iSel.sType == "Wall Item") || (this.iSel.sType == "Floor Item")))
                            {
                                _local_5 = (int(this.iSel.iQty) - int(this.iSel.bEquip));
                                if (_local_5 > 1)
                                {
                                    _local_3.qtySel = {
                                        "min":1,
                                        "max":_local_5
                                    };
                                };
                            }
                            else
                            {
                                _local_3.qtySel = {
                                    "min":1,
                                    "max":_local_4
                                };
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

        protected function deleteRequest(_arg_1:Object):void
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

        protected function loadPreview(_arg_1:Object):void
        {
            this.ensureAssetLoader();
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

        protected function clearPreview():void
        {
            this.ensureAssetLoader();
            this.assetLoader.clearPreview();
            this.startKillStackProcessing();
            this.curItem = null;
        }

        protected function loadEnhancement(item:*):void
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
                trace(("[UI] ERR loadEnhancement: iidesign class: " + err.message));
            };
            mc.scaleX = (mc.scaleY = 3);
            this.mcPreview.addChild(mc);
            this.addGlow(mc);
        }

        protected function loadBag(_arg_1:*, _arg_2:Boolean=false):void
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

        protected function loadMisc(_arg_1:String, _arg_2:String):void
        {
            this.clearPreview();
            this.sLinkMisc = _arg_2;
            this.assetLoader.loadAsset((Game.serverFilePath + _arg_1), _arg_2, "misc", this.onLoadMiscComplete, this.onLoadError);
        }

        protected function loadWeapon(_arg_1:String, _arg_2:String):void
        {
            this.clearPreview();
            this.sLinkWeapon = _arg_2;
            this.assetLoader.loadAsset((Game.serverFilePath + _arg_1), _arg_2, "weapon", this.onLoadWeaponComplete, this.onLoadError);
        }

        protected function loadCape(_arg_1:String, _arg_2:String):void
        {
            this.clearPreview();
            this.sLinkCape = _arg_2;
            this.assetLoader.loadAsset((Game.serverFilePath + _arg_1), _arg_2, "cape", this.onLoadCapeComplete, this.onLoadError);
        }

        protected function loadHelm(_arg_1:String, _arg_2:String):void
        {
            this.clearPreview();
            this.sLinkHelm = _arg_2;
            this.assetLoader.loadAsset((Game.serverFilePath + _arg_1), _arg_2, "helm", this.onLoadHelmComplete, this.onLoadError);
        }

        protected function loadPet(_arg_1:String, _arg_2:String):void
        {
            this.clearPreview();
            this.sLinkPet = _arg_2;
            this.assetLoader.loadAsset((Game.serverFilePath + _arg_1), _arg_2, "pet", this.onLoadPetComplete, this.onLoadError);
        }

        protected function loadHouse(_arg_1:String):void
        {
            this.clearPreview();
            var _local_2:String = _arg_1.substring(0, (_arg_1.length - 4));
            var _local_3:* = (("maps/" + _local_2) + "_preview.swf");
            this.previewArgs.sFile = _arg_1;
            this.assetLoader.loadAsset((Game.serverFilePath + _local_3), "", "house", this.onLoadHouseComplete, this.onLoadError);
        }

        protected function onLoadHouseComplete(_arg_1:Event, _arg_2:String, _arg_3:String):void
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
                this.settlePreview(_local_8);
            };
        }

        protected function loadArmor(_arg_1:String, _arg_2:String):void
        {
            this.clearPreview();
            this.sLinkArmor = _arg_2;
            this.assetLoader.loadAsset(((((Game.serverFilePath + "classes/") + this.rootClass.world.myAvatar.objData.strGender) + "/") + _arg_1), _arg_2, "armor", this.onLoadArmorComplete, this.onLoadError);
        }

        protected function onLoadMiscComplete(e:Event, linkage:String, type:String):void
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

        protected function onLoadWeaponComplete(e:Event, linkage:String, type:String):void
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

        protected function onLoadCapeComplete(_arg_1:Event, _arg_2:String, _arg_3:String):void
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

        protected function onLoadHelmComplete(_arg_1:Event, _arg_2:String, _arg_3:String):void
        {
            var _local_4:Class;
            var _local_5:*;
            var _local_6:Class;
            var _local_7:*;
            try
            {
                _local_4 = this.assetLoader.getDefinition(this.sLinkHelm);
                _local_5 = new (_local_4)();
                _local_5.scaleX = (_local_5.scaleY = 0.8);
                this.mcPreview.addChild(_local_5);
                try
                {
                    _local_6 = this.assetLoader.getDefinition((this.sLinkHelm + "_backhair"));
                    if (_local_6 != null)
                    {
                        _local_7 = new (_local_6)();
                        _local_7.x = (_local_5.getChildAt(0).x + 1);
                        _local_7.y = (_local_5.getChildAt(0).y - 28);
                        _local_7.scaleX = (_local_7.scaleY = 3.2);
                        _local_5.addChild(_local_7);
                        _local_5.setChildIndex(_local_7, 0);
                    };
                }
                catch(e0:Error)
                {
                };
                this.addGlow(_local_5);
            }
            catch(e:Error)
            {
            };
        }

        protected function onLoadArmorComplete(_arg_1:Event, _arg_2:String, _arg_3:String):void
        {
            var _local_4:* = this.mcPreview.addChild(new AvatarMC());
            _local_4.visible = false;
            _local_4.strGender = this.rootClass.world.myAvatar.objData.strGender;
            if (((this.btnMGender.visible) || (this.btnFGender.visible)))
            {
                _local_4.strGender = ((this.btnMGender.visible) ? "M" : "F");
            };
            var _local_5:Avatar = new Avatar(this.rootClass);
            _local_5.isCharPage = true;
            _local_5.objData = this.rootClass.copyObj(this.rootClass.world.myAvatar.objData);
            _local_4.pAV = _local_5;
            _local_4.pAV.pMC = _local_4;
            _local_4.world = MovieClip(Game.root).world;
            _local_4.hideHPBar();
            _local_4.name = "previewMCB";
            this.addGlow(_local_4.mcChar, false);
            _local_4.loadArmorPiecesFromDomain(this.sLinkArmor, this.assetLoader.applicationDomain);
            _local_4.visible = true;
            this.preventSpam = false;
        }

        protected function onLoadPetComplete(_arg_1:Event, _arg_2:String, _arg_3:String):void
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

        protected function addGlow(_arg_1:MovieClip, _arg_2:Boolean=true):void
        {
            _arg_1.filters = [WHITE_GLOW];
            if (_arg_2)
            {
                this.repositionPreview(_arg_1);
            };
        }

        public function repositionPreview(_arg_1:MovieClip):void
        {
            var _local_2:Rectangle = _arg_1.getBounds(this);
            if (_local_2.height > 175)
            {
                _arg_1.scaleX = (_arg_1.scaleX * (175 / _local_2.height));
                _arg_1.scaleY = (_arg_1.scaleY * (175 / _local_2.height));
            };
            _arg_1.x = (_arg_1.x - int(((_arg_1.getBounds(this).x + (_arg_1.getBounds(this).width / 2)) - (this.width / 2))));
            _arg_1.y = int((_arg_1.y - _arg_1.getBounds(this).y));
        }

        protected function loadHouseItem(_arg_1:String, _arg_2:String):void
        {
            this.clearPreview();
            this.previewArgs.sLink = _arg_2;
            this.assetLoader.loadAsset((Game.serverFilePath + _arg_1), _arg_2, "houseitem", this.onloadHouseItemComplete, this.onLoadError);
        }

        protected function onloadHouseItemComplete(_arg_1:Event, _arg_2:String, _arg_3:String):void
        {
            var _local_5:*;
            var _local_4:Class = this.assetLoader.getDefinition(this.previewArgs.sLink);
            if (_local_4 != null)
            {
                _local_5 = new (_local_4)();
                this.mcPreview.addChild(_local_5);
                this.addGlow(_local_5);
                this.settlePreview(_local_5);
            };
        }

        protected function settlePreview(mc:MovieClip):void
        {
            var onFrame:Function;
            var frames:int = 3;
            onFrame = function (_arg_1:Event):void
            {
                if (((--frames <= 0) || (!(mc.parent == mcPreview))))
                {
                    mc.removeEventListener(Event.ENTER_FRAME, onFrame);
                };
                if (mc.parent == mcPreview)
                {
                    repositionPreview(mc);
                };
            };
            mc.addEventListener(Event.ENTER_FRAME, onFrame);
        }

        protected function onLoadError(_arg_1:String):void
        {
            trace(("[Load] ERR LPFFrameItemPreview load: " + _arg_1));
        }

        protected function onWikiTTOver(_arg_1:MouseEvent):void
        {
            this.rootClass.ui.ToolTip.openWith({"str":"Search on Wiki"});
        }

        protected function onWikiTTOut(_arg_1:MouseEvent):void
        {
            this.rootClass.ui.ToolTip.close();
        }

        protected function onGenderTTOver(_arg_1:MouseEvent):void
        {
            this.rootClass.ui.ToolTip.openWith({"str":"Switch Gender"});
        }

        protected function onGenderTTOut(_arg_1:MouseEvent):void
        {
            this.rootClass.ui.ToolTip.close();
        }

        protected function onTryTTOver(_arg_1:MouseEvent):void
        {
            if (((this.rootClass.world.myAvatar.objData.eqp[this.iSel.sES]) && (this.iSel.sFile == this.rootClass.world.myAvatar.objData.eqp[this.iSel.sES].sFile)))
            {
                this.rootClass.ui.ToolTip.openWith({"str":"Revert Try Me"});
            }
            else
            {
                this.rootClass.ui.ToolTip.openWith({"str":"Try Me!"});
            };
        }

        protected function onTryTTOut(_arg_1:MouseEvent):void
        {
            this.rootClass.ui.ToolTip.close();
        }

        protected function onDeleteTTOver(_arg_1:MouseEvent):void
        {
            this.rootClass.ui.ToolTip.openWith({"str":"Delete item"});
        }

        protected function onDeleteTTOut(_arg_1:MouseEvent):void
        {
            this.rootClass.ui.ToolTip.close();
        }

        protected function onCoinTTOver(_arg_1:MouseEvent):void
        {
            this.rootClass.ui.ToolTip.openWith({"str":"This item requires Adventure Coins to purchase."});
        }

        protected function onCoinTTOut(_arg_1:MouseEvent):void
        {
            this.rootClass.ui.ToolTip.close();
        }

        protected function onUpgradeTTOver(_arg_1:MouseEvent):void
        {
            this.rootClass.ui.ToolTip.openWith({"str":"This item is exclusive to upgraded members."});
        }

        protected function onUpgradeTTOut(_arg_1:MouseEvent):void
        {
            this.rootClass.ui.ToolTip.close();
        }

        protected function onEF(_arg_1:Event):void
        {
            if (this.assetLoader != null)
            {
                this.assetLoader.processKillStack();
                this.stopKillStackProcessing();
            };
        }


    }
}//package 

