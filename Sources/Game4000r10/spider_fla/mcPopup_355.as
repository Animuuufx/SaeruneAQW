// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//spider_fla.mcPopup_355

package spider_fla
{
    import flash.display.MovieClip;
    import flash.display.SimpleButton;
    import flash.events.Event;
    import flash.display.Loader;
    import flash.events.MouseEvent;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import flash.system.*;
    import flash.text.*;
    import flash.net.*;
    import flash.ui.*;
    import flash.media.*;
    import flash.utils.*;
    import flash.filters.*;
    import flash.external.*;
    import flash.accessibility.*;
    import flash.errors.*;
    import flash.net.drm.*;
    import flash.text.ime.*;

    public dynamic class mcPopup_355 extends MovieClip 
    {

        public var GuildBG:MovieClip;
        public var cnt:FactionsMC;
        public var mcBag:SimpleButton;
        public var mcBook:MovieClip;
        public var mcCharpanel:CharpanelMC;
        public var mcCustomize:MovieClip;
        public var mcCustomizeArmor:MovieClip;
        public var mcHouseItemHandle:HouseItemHandleMC;
        public var mcHouseMenu:HouseMenu;
        public var mcHouseOptions:MovieClip;
        public var mcHouseShop:HouseShop;
        public var mcMap:MovieClip;
        public var mcNews:MovieClip;
        public var mcPVPPanel:PVPPanelMC;
        public var mcTempInventory:TempInventory;
        public var reportMC:MovieClip;
        public var rootClass:MovieClip;
        public var world:MovieClip;
        public var fData:Object;
        public var layout:LPFLayout;
        public var guild:*;
        public var li:mcGuildListItem;
        public var onlineCount:int;
        public var Rank:int;
        public var maxGuildSlots:int;
        public var i:*;
        public var hRun:Number;
        public var dRun:Number;
        public var oy:Number;
        public var mbY:int;
        public var mhY:int;
        public var mbD:int;
        public var mDown:Boolean;
		public var mcTitles:MovieClip;
		public var mcRedeem:MovieClip;


        public function mcPopup_355()
        {
            addFrameScript(1, this.frame2, 2, this.frame3, 6, this.frame7, 15, this.frame16, 23, this.frame24, 29, this.frame30, 39, this.frame40, 48, this.frame49, 58, this.frame59, 65, this.frame66, 72, this.frame73, 78, this.frame79, 87, this.frame88, 95, this.frame96, 103, this.frame104, 112, this.frame113, 121, this.frame122, 129, this.frame130, 139, this.frame140, 149, this.frame150, 160, this.frame161, 168, this.frame169, 175, this.frame176, 182, this.frame183, 189, this.frame190, 205, this.frame206);
        }

        public function initRefs():void
        {
            if (stage)
            {
                this.rootClass = (stage.getChildAt(0) as MovieClip);
                this.world = ((this.rootClass) ? (this.rootClass.world as MovieClip) : null);
            };
        }

        public function fOpen(_arg_1:String, _arg_2:Object=null):void
        {
            trace(("fOpen > " + _arg_1));
            if (currentLabel != _arg_1)
            {
                this.fClose();
                if (_arg_2 != null)
                {
                    this.fData = _arg_2;
                };
                gotoAndPlay(_arg_1);
                visible = true;
            };
        }

        public function fClose():*
        {
            var _local_1:MovieClip = MovieClip(this);
            if (((!(_local_1.mcHouseMenu == null)) && (!(_local_1.mcHouseMenu.fClose == null))))
            {
                _local_1.mcHouseMenu.fClose();
            };
            var _local_2:MovieClip = (getChildByName("mcInventory") as MovieClip);
            if (((_local_2) && (!(_local_2.fClose == null))))
            {
                _local_2.fClose();
            };
            var _local_3:MovieClip = (getChildByName("mcShop") as MovieClip);
            if (((_local_3) && (!(_local_3.fClose == null))))
            {
                _local_3.fClose();
            };
            var _local_4:MovieClip = (getChildByName("mcBank") as MovieClip);
            if (((_local_4) && (!(_local_4.fClose == null))))
            {
                _local_4.fClose();
            };
            var _local_5:MovieClip = (getChildByName("mcCharpanel") as MovieClip);
            if (((_local_5) && (!(_local_5.fClose == null))))
            {
                _local_5.fClose();
            };
            var _local_6:MovieClip = (getChildByName("mcO") as MovieClip);
            if (((_local_6) && (!(_local_6.fClose == null))))
            {
                _local_6.fClose();
            };
        }

        public function onClose(_arg_1:Event=null):void
        {
            trace("mcPopup.onClose >");
            if (((!(currentLabel == "Init")) && (!(currentFrame == 1))))
            {
                this.fClose();
                if (((!(MovieClip(Game.root) == null)) && (!(MovieClip(Game.root).mixer == null))))
                {
                    MovieClip(Game.root).mixer.playSound("Click");
                };
                if ((((((this.world) && (!(this.world.isMyHouse == null))) && (this.world.isMyHouse())) && (!(this.world.mapLoadInProgress))) && (!(currentLabel == "House"))))
                {
                    gotoAndPlay("House");
                }
                else
                {
                    trace(" > init");
                    gotoAndPlay("Init");
                };
            };
        }

        public function loadMap(_arg_1:String):*
        {
            this.mcMap.removeChildAt(0);
            var _local_2:Loader = new Loader();
            _local_2.load(new URLRequest((Game.serverFilePath + _arg_1)), new LoaderContext(false, ApplicationDomain.currentDomain));
            this.mcMap.addChild(_local_2);
        }

        public function loadNews(_arg_1:String):*
        {
            this.mcNews.removeChildAt(0);
            var _local_2:Loader = new Loader();
            _local_2.load(new URLRequest((Game.serverFilePath + _arg_1)), new LoaderContext(false, ApplicationDomain.currentDomain));
            this.mcNews.addChild(_local_2);
        }

        public function loadBook(_arg_1:String):*
        {
            trace((Game.serverFilePath + _arg_1));
            this.mcBook.removeChildAt(0);
            if (this.rootClass.newInstance)
            {
                this.rootClass.newInstance = false;
                this.rootClass.bolContent.gotoAndStop("NavMenu");
            };
            this.mcBook.addChild(this.rootClass.bolContent);
        }

        public function updateGuildWindow():void
        {
            var _local_1:MovieClip;
            var _local_2:int;
            if (((this.rootClass.world.myAvatar.objData.guildRank == 3) && (this.rootClass.world.myAvatar.objData.guild.MaxMembers < this.maxGuildSlots)))
            {
                _local_1 = this.GuildBG.mcBuyButtons;
                _local_2 = (this.maxGuildSlots - int(this.rootClass.world.myAvatar.objData.guild.MaxMembers));
                this.GuildBG.tSlots.text = ((String(this.rootClass.world.myAvatar.objData.guild.MaxMembers) + "/") + String(this.maxGuildSlots));
                _local_1.txtRest.text = (("(" + String(_local_2)) + ")");
                _local_1.txtRestCost.text = (String((_local_2 * 200)) + " AC");
                _local_1.txtCoins.text = String(this.rootClass.world.myAvatar.objData.intCoins);
                _local_1.btnOne.addEventListener(MouseEvent.CLICK, this.onBuyClick, false, 0, true);
                _local_1.btnRest.addEventListener(MouseEvent.CLICK, this.onBuyClick, false, 0, true);
            }
            else
            {
                this.GuildBG.tSlots.text = ((String(this.rootClass.world.myAvatar.objData.guild.MaxMembers) + "/") + String(this.maxGuildSlots));
                this.GuildBG.mcBuyButtons.visible = false;
            };
        }

        public function onBuyClick(_arg_1:MouseEvent):void
        {
            var _local_2:int;
            switch (_arg_1.currentTarget.name)
            {
                case "btnOne":
                    _local_2 = 1;
                    break;
                case "btnRest":
                    _local_2 = (this.maxGuildSlots - int(this.rootClass.world.myAvatar.objData.guild.MaxMembers));
                    break;
            };
            if ((_local_2 * 200) > this.rootClass.world.myAvatar.objData.intCoins)
            {
                this.rootClass.MsgBox.notify("You do not have enough ACs to purchase this.");
            }
            else
            {
                this.rootClass.world.addMemSlots(_local_2);
            };
        }

        public function getRank(_arg_1:int):String
        {
            var _local_2:* = "";
            switch (Number(_arg_1))
            {
                case 0:
                    _local_2 = "Duffer";
                    break;
                case 1:
                    _local_2 = "Member";
                    break;
                case 2:
                    _local_2 = "Officer";
                    break;
                case 3:
                    _local_2 = "Leader";
                    break;
            };
            return (_local_2);
        }

        public function onGClose(_arg_1:MouseEvent):void
        {
            this.GuildBG.scr.hit.removeEventListener(MouseEvent.MOUSE_DOWN, this.onScrDown);
            stage.removeEventListener(MouseEvent.MOUSE_UP, this.onScrUp);
            this.GuildBG.scr.h.removeEventListener(Event.ENTER_FRAME, this.hEF);
            this.GuildBG.guildDisplay.removeEventListener(Event.ENTER_FRAME, this.dEF);
            this.GuildBG.mcBuyButtons.btnOne.removeEventListener(MouseEvent.CLICK, this.onBuyClick);
            this.GuildBG.mcBuyButtons.btnFive.removeEventListener(MouseEvent.CLICK, this.onBuyClick);
            this.GuildBG.mcBuyButtons.btnRest.removeEventListener(MouseEvent.CLICK, this.onBuyClick);
            this.onClose();
        }

        public function onScrDown(_arg_1:MouseEvent):*
        {
            this.mbY = int(mouseY);
            this.mhY = int(this.GuildBG.scr.h.y);
            this.mDown = true;
        }

        public function onScrUp(_arg_1:MouseEvent):void
        {
            this.mDown = false;
        }

        public function hEF(_arg_1:Event):*
        {
            var _local_2:*;
            if (this.mDown)
            {
                _local_2 = this.GuildBG.scr;
                this.mbD = (int(mouseY) - this.mbY);
                _local_2.h.y = (this.mhY + this.mbD);
                if ((_local_2.h.y + _local_2.h.height) > _local_2.b.height)
                {
                    _local_2.h.y = int((_local_2.b.height - _local_2.h.height));
                };
                if (_local_2.h.y < 0)
                {
                    _local_2.h.y = 0;
                };
            };
        }

        public function dEF(_arg_1:Event):*
        {
            var _local_2:* = this.GuildBG.scr;
            var _local_3:* = this.GuildBG.guildDisplay;
            var _local_4:* = (-(_local_2.h.y) / this.hRun);
            var _local_5:* = (int((_local_4 * this.dRun)) + this.oy);
            if (Math.abs((_local_5 - _local_3.y)) > 0.2)
            {
                _local_3.y = (_local_3.y + ((_local_5 - _local_3.y) / 4));
            }
            else
            {
                _local_3.y = _local_5;
            };
        }

        internal function frame2():*
        {
            if (stage)
            {
                this.initRefs();
            }
            else
            {
                addEventListener(Event.ADDED_TO_STAGE, function (_arg_1:Event):void
                {
                    removeEventListener(Event.ADDED_TO_STAGE, arguments.callee);
                    initRefs();
                }, false, 0, true);
            };
            this.fData = {};
            trace("mcPopup init");
            visible = false;
            stop();
        }

        internal function frame3():*
        {
            this.rootClass = ((stage) ? (stage.getChildAt(0) as MovieClip) : null);
            this.world = ((this.rootClass) ? (this.rootClass.world as MovieClip) : null);
            this.fData = {};
            visible = false;
            if (((!(this.rootClass.mcO == null)) && (this.rootClass.getChildByName("mcO"))))
            {
                this.removeChild(this.rootClass.mcO);
            };
            stop();
        }

        internal function frame7():*
        {
            this.rootClass = ((stage) ? (stage.getChildAt(0) as MovieClip) : null);
            this.world = ((this.rootClass) ? (this.rootClass.world as MovieClip) : null);
            this.layout = (addChild(new LPFLayoutInvShopEnh()) as LPFLayoutInvShopEnh);
            this.layout.name = "mcInventory";
            this.layout.fOpen({
                "fData":{
                    "itemsInv":this.world.myAvatar.items,
                    "objData":this.world.myAvatar.objData
                },
                "r":{
                    "x":0,
                    "y":0,
                    "w":stage.stageWidth,
                    "h":stage.stageHeight
                },
                "sMode":"inventory"
            });
            this.layout = null;
            stop();
        }

        internal function frame16():*
        {
            stop();
        }

        internal function frame24():*
        {
            this.rootClass = ((stage) ? (stage.getChildAt(0) as MovieClip) : null);
            this.world = ((this.rootClass) ? (this.rootClass.world as MovieClip) : null);
            this.layout = (addChild(new LPFLayoutInvShopEnh()) as LPFLayoutInvShopEnh);
            this.layout.name = "mcShop";
            this.layout.fOpen({
                "fData":{
                    "itemsShop":this.world.shopinfo.items,
                    "itemsInv":this.world.myAvatar.items,
                    "objData":this.world.myAvatar.objData,
                    "shopinfo":this.world.shopinfo
                },
                "r":{
                    "x":0,
                    "y":0,
                    "w":stage.stageWidth,
                    "h":stage.stageHeight
                },
                "sMode":"shopBuy"
            });
            this.layout = null;
            stop();
        }

        internal function frame30():*
        {
            this.rootClass = ((stage) ? (stage.getChildAt(0) as MovieClip) : null);
            this.world = ((this.rootClass) ? (this.rootClass.world as MovieClip) : null);
            this.layout = (addChild(new LPFLayoutMergeShop()) as LPFLayoutMergeShop);
            this.layout.name = "mcShop";
            this.layout.fOpen({
                "fData":{
                    "itemsShop":this.world.shopinfo.items,
                    "itemsInv":this.world.myAvatar.items,
                    "objData":this.world.myAvatar.objData
                },
                "r":{
                    "x":0,
                    "y":0,
                    "w":stage.stageWidth,
                    "h":stage.stageHeight
                },
                "sMode":"shopBuy"
            });
            this.layout = null;
            stop();
        }

        internal function frame40():*
        {
            stop();
        }

        internal function frame49():*
        {
            this.rootClass = ((stage) ? (stage.getChildAt(0) as MovieClip) : null);
            this.world = ((this.rootClass) ? (this.rootClass.world as MovieClip) : null);
            this.layout = (addChild(new LPFLayoutBank()) as LPFLayoutBank);
            this.layout.name = "mcBank";
            this.layout.fOpen({
                "fData":{
                    "itemsB":this.world.bankinfo.items,
                    "itemsI":this.world.myAvatar.items,
                    "objData":this.world.myAvatar.objData
                },
                "r":{
                    "x":0,
                    "y":0,
                    "w":stage.stageWidth,
                    "h":stage.stageHeight
                },
                "sMode":"bank"
            });
            this.layout = null;
            stop();
        }

        internal function frame59():*
        {
            this.rootClass = ((stage) ? (stage.getChildAt(0) as MovieClip) : null);
            this.world = ((this.rootClass) ? (this.rootClass.world as MovieClip) : null);
            if (!this.rootClass.TRAVEL_DATA_READY)
            {
                this.rootClass.getTravelMapData();
            }
            else
            {
                this.loadMap(this.rootClass.world.objInfo.sMap);
            };
            stop();
        }

        internal function frame66():*
        {
            this.rootClass = ((stage) ? (stage.getChildAt(0) as MovieClip) : null);
            this.world = ((this.rootClass) ? (this.rootClass.world as MovieClip) : null);
            this.loadNews(this.rootClass.world.objInfo.sNews);
            stop();
        }

        internal function frame73():*
        {
            this.rootClass = ((stage) ? (stage.getChildAt(0) as MovieClip) : null);
            this.world = ((this.rootClass) ? (this.rootClass.world as MovieClip) : null);
            if (!this.rootClass.BOOK_DATA_READY)
            {
                this.rootClass.retrieveBook();
            }
            else
            {
                this.loadBook(this.rootClass.world.objInfo.sBook);
            };
            stop();
        }

        internal function frame79():*
        {
            this.rootClass = ((stage) ? (stage.getChildAt(0) as MovieClip) : null);
            this.world = ((this.rootClass) ? (this.rootClass.world as MovieClip) : null);
            this.rootClass.mcO = ((this.rootClass.mcO == null) ? (new mcOption(this.rootClass) as MovieClip) : this.rootClass.mcO);
            this.addChild(this.rootClass.mcO);
            this.rootClass.mcO.name = "mcO";
            this.rootClass.mcO.x = 600;
            this.rootClass.mcO.y = 100;
            if (this.fData.Account == null)
            {
                this.rootClass.mcO.Init();
            }
            else
            {
                if (this.fData.Account != null)
                {
                    delete this.fData.Account;
                    this.rootClass.mcO.InitAccount();
                };
            };
            stop();
        }

        internal function frame88():*
        {
            stop();
        }

        internal function frame96():*
        {
            stop();
        }

        internal function frame104():*
        {
            stop();
        }

        internal function frame113():*
        {
            stop();
        }

        internal function frame122():*
        {
            this.mcHouseMenu.visible = false;
            this.mcHouseItemHandle.visible = false;
            this.mcHouseMenu.fOpen("default");
            stop();
        }

        internal function frame130():*
        {
            stop();
        }

        internal function frame140():*
        {
            stop();
        }

        internal function frame150():*
        {
            stop();
        }

        internal function frame161():*
        {
            this.rootClass = ((stage) ? (stage.getChildAt(0) as MovieClip) : null);
            this.world = ((this.rootClass) ? (this.rootClass.world as MovieClip) : null);
            this.GuildBG.btnClose.addEventListener(MouseEvent.CLICK, this.onGClose, false, 0, true);
            this.guild = this.rootClass.world.myAvatar.objData.guild;
            this.GuildBG.tTitle.text = this.guild.Name;
            this.onlineCount = 0;
            this.maxGuildSlots = 225;
            this.i = 0;
            while (this.i < this.guild.ul.length)
            {
                this.li = new mcGuildListItem();
                this.li.x = 0;
                this.li.y = (this.i * 17);
                this.li.tName.text = String(this.guild.ul[this.i].userName);
                this.li.tRank.text = this.getRank(this.guild.ul[this.i].Rank);
                this.li.tServer.text = this.guild.ul[this.i].Server;
                this.li.tLevel.text = String(this.guild.ul[this.i].Level);
                if (this.guild.ul[this.i].Server.toLowerCase() != "offline")
                {
                    this.onlineCount++;
                };
                this.GuildBG.guildDisplay.addChild(this.li);
                this.i++;
            };
            this.GuildBG.tMemCount.text = (((String(this.onlineCount) + "/") + String(this.guild.ul.length)) + " Online");
            this.GuildBG.guildDisplay.mask = this.GuildBG.cntMask;
            if (this.GuildBG.guildDisplay.height > this.GuildBG.cntMask.height)
            {
                this.GuildBG.scr.visible = true;
                this.GuildBG.scr.hit.alpha = 0;
                this.GuildBG.scr.h.height = int(((this.GuildBG.cntMask.height / this.GuildBG.guildDisplay.height) * this.GuildBG.scr.b.height));
                this.hRun = (this.GuildBG.scr.b.height - this.GuildBG.scr.h.height);
                this.dRun = ((this.GuildBG.guildDisplay.height - this.GuildBG.cntMask.height) + 5);
                this.oy = this.GuildBG.guildDisplay.y;
                this.GuildBG.scr.hit.addEventListener(MouseEvent.MOUSE_DOWN, this.onScrDown, false, 0, true);
                stage.addEventListener(MouseEvent.MOUSE_UP, this.onScrUp, false, 0, true);
                this.GuildBG.scr.h.addEventListener(Event.ENTER_FRAME, this.hEF, false, 0, true);
                this.GuildBG.guildDisplay.addEventListener(Event.ENTER_FRAME, this.dEF, false, 0, true);
            }
            else
            {
                this.GuildBG.scr.visible = false;
            };
            this.updateGuildWindow();
            this.mDown = false;
        }

        internal function frame169():*
        {
            this.rootClass = ((stage) ? (stage.getChildAt(0) as MovieClip) : null);
            this.world = ((this.rootClass) ? (this.rootClass.world as MovieClip) : null);
            this.layout = (addChild(new LPFLayoutHouseInvShop()) as LPFLayoutHouseInvShop);
            this.layout.name = "mcInventory";
            this.layout.fOpen({
                "fData":{
                    "itemsInv":this.world.myAvatar.houseitems,
                    "objData":this.world.myAvatar.objData
                },
                "r":{
                    "x":0,
                    "y":0,
                    "w":stage.stageWidth,
                    "h":stage.stageHeight
                },
                "sMode":"inventory"
            });
            this.layout = null;
            stop();
        }

        internal function frame176():*
        {
            this.rootClass = ((stage) ? (stage.getChildAt(0) as MovieClip) : null);
            this.world = ((this.rootClass) ? (this.rootClass.world as MovieClip) : null);
            this.layout = (addChild(new LPFLayoutHouseBank()) as LPFLayoutHouseBank);
            this.layout.name = "mcBank";
            this.layout.fOpen({
                "fData":{
                    "itemsB":this.world.bankinfo.items,
                    "itemsI":this.world.myAvatar.houseitems,
                    "objData":this.world.myAvatar.objData
                },
                "r":{
                    "x":0,
                    "y":0,
                    "w":stage.stageWidth,
                    "h":stage.stageHeight
                },
                "sMode":"bank"
            });
            this.layout = null;
            stop();
        }

        internal function frame183():*
        {
            this.rootClass = ((stage) ? (stage.getChildAt(0) as MovieClip) : null);
            this.world = ((this.rootClass) ? (this.rootClass.world as MovieClip) : null);
            this.layout = (addChild(new LPFLayoutHouseInvShop()) as LPFLayoutHouseInvShop);
            this.layout.name = "mcShop";
            this.layout.fOpen({
                "fData":{
                    "itemsShop":this.world.shopinfo.items,
                    "itemsInv":this.world.myAvatar.houseitems,
                    "objData":this.world.myAvatar.objData,
                    "shopinfo":this.world.shopinfo
                },
                "r":{
                    "x":0,
                    "y":0,
                    "w":stage.stageWidth,
                    "h":stage.stageHeight
                },
                "sMode":"shopBuy"
            });
            this.layout = null;
            stop();
        }

        internal function frame190():*
        {
            this.rootClass = ((stage) ? (stage.getChildAt(0) as MovieClip) : null);
            this.world = ((this.rootClass) ? (this.rootClass.world as MovieClip) : null);
            this.rootClass.requestInterface("guild/guildpanel.swf", "guildPanel");
            stop();
        }

        // Hold the Titles popup frame; otherwise the timeline runs into Init.
        internal function frame206():*
        {
            stop();
        }


    }
}//package spider_fla

