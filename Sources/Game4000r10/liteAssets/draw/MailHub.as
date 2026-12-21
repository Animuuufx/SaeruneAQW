// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.draw.MailHub

package liteAssets.draw
{
    import flash.geom.ColorTransform;
    import flash.display.MovieClip;
    import flash.display.Sprite;
    import flash.display.Shape;
    import flash.filters.GlowFilter;
    import flash.geom.Rectangle;
    import flash.text.TextField;
    import flash.display.DisplayObject;
    import flash.events.Event;
    import flash.display.Graphics;
    import flash.geom.Matrix;
    import flash.events.MouseEvent;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import liteAssets.mobile.*;
    import flash.utils.*;
    import flash.filters.*;

    public class MailHub 
    {

        private static const TRIM:uint = 13145646;
        private static const CX:int = 460;
        private static const CY:int = 417;
        private static const PR:Number = 11;
        private static const FALLBACK_CX:int = 25;
        private static const FALLBACK_TOP:int = 93;
        private static const TOAST_Y:int = 353;
        private static const PRESSED_CT:ColorTransform = new ColorTransform(0.75, 0.75, 0.75);
        private static const PLAIN_CT:ColorTransform = new ColorTransform();

        public var rootClass:MovieClip;
        public var mails:Array = [];
        private var window:MailWindow;
        private var hudBtn:Sprite;
        private var hudBg:Shape;
        private var hudGloss:Shape;
        private var hudEnvelope:Shape;
        private var hudBadge:Sprite;
        private var hudHover:Boolean = false;
        private var pulseActive:Boolean = false;
        private var pulseT0:int = 0;
        private var attention:Boolean = false;
        private var readIds:Object = {};
        private var claimTimer:uint = 0;
        private var pulseGlow:GlowFilter = new GlowFilter(16767083, 0.25, 10, 10, 2);
        private var pulseFilters:Array = [null];
        private var hoverGlow:GlowFilter = new GlowFilter(16767083, 0.9, 10, 10, 2.5);
        private var badgeGlow:Array = [new GlowFilter(0, 0.6, 2, 2, 2, 2)];
        private var hudPressed:Boolean = false;
        private var hudMode:String = "";
        private var moving:Boolean = false;
        private var moveT0:int = 0;
        private var restSlot:Rectangle;
        private var firstListDone:Boolean = false;
        private var lastList:int = 0;
        private var destroyed:Boolean = false;
        private var nextCursor:int = 0;
        private var pageBusy:Boolean = false;
        private var pageAt:int = 0;
        private var pageCursor:int = 0;
        private var pageTimer:uint = 0;
        private var firstTimer:uint = 0;
        private var listSentAt:int = -100000;
        private var pushed:Array = [];
        private var bodyWant:Object = null;
        private var bodyTimer:uint = 0;
        private var bodyWaitTimer:uint = 0;
        private var bodyWaitFor:Object = null;
        private var lastBodyAt:int = -100000;
        private var toastSprite:Sprite;
        private var toastCloseTF:TextField;
        private var toastFinalX:Number = 0;
        private var toastState:String = "";
        private var toastPhase:Number = 0;
        private var toastLastTick:int = 0;
        private var toastHover:Boolean = false;
        private var ringArt:DisplayObject;
        private var pulseSkip:Boolean = false;
        private var pulseLastA:Number = -1;

        public function MailHub(_arg_1:MovieClip)
        {
            this.rootClass = _arg_1;
        }

        private static function attachItems(_arg_1:Array, _arg_2:Object):void
        {
            var _local_3:Object;
            var _local_4:Object;
            if (_arg_2 == null)
            {
                return;
            };
            for each (_local_3 in _arg_1)
            {
                if (!((_local_3 == null) || (_local_3.att == null)))
                {
                    for each (_local_4 in _local_3.att)
                    {
                        if (((!(_local_4 == null)) && (!(_local_4.iid == null))))
                        {
                            _local_4.it = _arg_2[_local_4.iid];
                        };
                    };
                };
            };
        }

        private static function newestFirst(_arg_1:Object, _arg_2:Object):Number
        {
            var _local_3:Number = (Number(_arg_2.sent) - Number(_arg_1.sent));
            if (_local_3 != 0)
            {
                return (_local_3);
            };
            return (Number(_arg_2.id) - Number(_arg_1.id));
        }

        private static function dropNulls(_arg_1:Array):Array
        {
            var _local_2:Array = [];
            var _local_3:int;
            while (_local_3 < _arg_1.length)
            {
                if (_arg_1[_local_3] != null)
                {
                    _local_2.push(_arg_1[_local_3]);
                };
                _local_3++;
            };
            return (_local_2);
        }

        private static function hudSlot(_arg_1:MovieClip):Rectangle
        {
            var _local_2:MovieClip;
            var _local_3:DisplayObject;
            var _local_4:Rectangle;
            var _local_5:Number;
            var _local_6:Number;
            var _local_7:Number;
            try
            {
                _local_2 = _arg_1.ui;
                _local_3 = (_local_2.iconQuest as DisplayObject);
                if (_local_3 != null)
                {
                    _local_4 = _local_3.getBounds(_local_2);
                    if (((((_local_4.width > 8) && (_local_4.height > 8)) && (_local_4.width < 80)) && (_local_4.height < 80)))
                    {
                        _local_5 = Math.round(Math.min(_local_4.width, _local_4.height));
                        _local_6 = ((_local_4.x + (_local_4.width / 2)) - 13);
                        _local_7 = ((_local_4.y + (_local_4.height / 2)) - 25);
                        return (new Rectangle(Math.round((_local_6 - (_local_5 / 2))), Math.round((_local_7 - (_local_5 / 2))), _local_5, _local_5));
                    };
                };
            }
            catch(e:Error)
            {
            };
            return (new Rectangle(Math.max(2, ((FALLBACK_CX - PR) - 22)), (FALLBACK_TOP - 50), (PR * 2), (PR * 2)));
        }


        private function applyServerOffset():void
        {
            var _local_1:Number = 0;
            var _local_2:Number = 0;
            try
            {
                _local_1 = Number(this.rootClass["ts_login_server"]);
                _local_2 = Number(this.rootClass["ts_login_client"]);
            }
            catch(err:Error)
            {
            };
            MailArt.serverOffsetMs = (((((isNaN(_local_1)) || (isNaN(_local_2))) || (_local_1 <= 0)) || (_local_2 <= 0)) ? 0 : (Math.round(((_local_1 - _local_2) / 900000)) * 900000));
        }

        public function start():void
        {
            this.applyServerOffset();
            try
            {
                this.buildHud();
                this.sendList(0);
            }
            catch(e:Error)
            {
            };
        }

        public function destroy():void
        {
            try
            {
                if (this.destroyed)
                {
                    return;
                };
                this.destroyed = true;
                clearTimeout(this.claimTimer);
                clearTimeout(this.bodyTimer);
                clearTimeout(this.bodyWaitTimer);
                clearTimeout(this.pageTimer);
                clearTimeout(this.firstTimer);
                this.closeWindow();
                this.removeToast();
                this.stopPulse();
                if (this.hudBtn != null)
                {
                    this.hudBtn.removeEventListener(MouseEvent.ROLL_OVER, this.onHudOver);
                    this.hudBtn.removeEventListener(MouseEvent.ROLL_OUT, this.onHudOut);
                    this.hudBtn.removeEventListener(MouseEvent.CLICK, this.onHudClick);
                    this.hudBtn.removeEventListener(MouseEvent.MOUSE_DOWN, this.onHudDown);
                    this.hudBtn.removeEventListener(MouseEvent.MOUSE_UP, this.onHudUp);
                    this.hudBtn.removeEventListener(Event.ENTER_FRAME, this.onMoveFrame);
                    if (this.hudBtn.parent != null)
                    {
                        this.hudBtn.parent.removeChild(this.hudBtn);
                    };
                    this.hudBtn = null;
                    this.ringArt = null;
                };
                try
                {
                    if (((!(this.rootClass == null)) && (!(this.rootClass.ui == null))))
                    {
                        this.rootClass.ui.ToolTip.close();
                    };
                }
                catch(eT:Error)
                {
                };
            }
            catch(e:Error)
            {
            };
        }

        public function onPacket(_arg_1:Object):void
        {
            try
            {
                switch (String(_arg_1.cmd))
                {
                    case "mailList":
                        this.onMailList(_arg_1);
                        break;
                    case "mailNew":
                        this.onMailNew(_arg_1);
                        break;
                    case "mailClaim":
                        this.onMailClaim(_arg_1);
                        break;
                    case "mailBody":
                        this.onMailBody(_arg_1);
                        break;
                };
            }
            catch(e:Error)
            {
            };
        }

        public function openWindow():void
        {
            var uiC:MovieClip;
            try
            {
                if (this.window == null)
                {
                    this.window = new MailWindow(this);
                };
                uiC = this.rootClass.ui;
                try
                {
                    uiC.addChildAt(this.window, uiC.getChildIndex(uiC.mcPopup));
                }
                catch(eIdx:Error)
                {
                    uiC.addChild(window);
                };
                this.attention = false;
                this.stopPulse();
                this.refreshBadge();
                this.removeToast();
                if ((getTimer() - this.lastList) > 300000)
                {
                    this.requestFirstPage();
                };
                this.window.refresh();
            }
            catch(e:Error)
            {
            };
        }

        public function closeWindow():void
        {
            try
            {
                if (this.window != null)
                {
                    this.window.destroy();
                    if (this.window.parent != null)
                    {
                        this.window.parent.removeChild(this.window);
                    };
                    this.window = null;
                };
                if (((!(this.rootClass == null)) && (!(this.rootClass.ui == null))))
                {
                    this.rootClass.ui.ToolTip.close();
                };
            }
            catch(e:Error)
            {
            };
        }

        public function unreadCount():int
        {
            var _local_2:Object;
            var _local_1:int;
            for each (_local_2 in this.mails)
            {
                if (((!(_local_2 == null)) && (!(_local_2.read))))
                {
                    _local_1++;
                };
            };
            return (_local_1);
        }

        public function isClaimed(_arg_1:Object):Boolean
        {
            var _local_2:Object;
            if ((((_arg_1 == null) || (_arg_1.att == null)) || (_arg_1.att.length == 0)))
            {
                return (true);
            };
            for each (_local_2 in _arg_1.att)
            {
                if (((_local_2 == null) || (!(_local_2.ok == 1))))
                {
                    return (false);
                };
            };
            return (true);
        }

        public function hasRewards(_arg_1:Object):Boolean
        {
            return ((((!(_arg_1 == null)) && (!(_arg_1.att == null))) && (_arg_1.att.length > 0)) && (!(this.isClaimed(_arg_1))));
        }

        public function markRead(_arg_1:Object):void
        {
            try
            {
                if (((_arg_1 == null) || (_arg_1.read)))
                {
                    return;
                };
                _arg_1.read = 1;
                this.readIds[_arg_1.id] = true;
                this.send("mailRead", [_arg_1.id]);
                this.refreshBadge();
            }
            catch(e:Error)
            {
            };
        }

        public function claim(_arg_1:Object):void
        {
            try
            {
                if ((((_arg_1 == null) || (_arg_1.busy)) || (this.isClaimed(_arg_1))))
                {
                    return;
                };
                _arg_1.busy = true;
                _arg_1.busyAt = getTimer();
                _arg_1.claimMsg = null;
                clearTimeout(this.claimTimer);
                this.claimTimer = setTimeout(this.onClaimTimeout, 6000);
                this.send("mailClaim", [_arg_1.id]);
                _arg_1.busyN = this.rootClass.sfc.sentCount;
                if (this.window != null)
                {
                    this.window.refresh();
                };
            }
            catch(e:Error)
            {
            };
        }

        private function onClaimTimeout():void
        {
            var _local_1:int;
            var _local_2:Boolean;
            var _local_3:int;
            var _local_4:Object;
            var _local_5:int;
            try
            {
                _local_1 = getTimer();
                _local_2 = false;
                _local_3 = 0;
                for each (_local_4 in this.mails)
                {
                    if (_local_4.busy)
                    {
                        if ((((_local_1 - int(_local_4.busyAt)) >= 6000) && ((this.rootClass.sfc.resuming) || (!(this.rootClass.sfc.taken(int(_local_4.busyN)))))))
                        {
                            _local_4.busyAt = _local_1;
                        };
                        _local_5 = (6000 - (_local_1 - int(_local_4.busyAt)));
                        if (_local_5 <= 100)
                        {
                            _local_4.busy = false;
                            _local_2 = true;
                        }
                        else
                        {
                            if (((_local_3 == 0) || (_local_5 < _local_3)))
                            {
                                _local_3 = _local_5;
                            };
                        };
                    };
                };
                if (_local_3 > 0)
                {
                    this.claimTimer = setTimeout(this.onClaimTimeout, _local_3);
                };
                if (_local_2)
                {
                    this.refresh();
                };
            }
            catch(e:Error)
            {
            };
        }

        public function hasMore():Boolean
        {
            return (this.nextCursor > 0);
        }

        public function loadMore():void
        {
            var _local_1:int;
            try
            {
                if (((this.destroyed) || (this.nextCursor <= 0)))
                {
                    return;
                };
                if (((this.pageBusy) && ((getTimer() - this.pageAt) < 5000)))
                {
                    return;
                };
                clearTimeout(this.pageTimer);
                _local_1 = (1100 - (getTimer() - this.listSentAt));
                if (_local_1 > 0)
                {
                    this.pageTimer = setTimeout(this.loadMore, _local_1);
                    return;
                };
                this.pageBusy = true;
                this.pageAt = getTimer();
                this.pageCursor = this.nextCursor;
                this.sendList(this.nextCursor);
            }
            catch(e:Error)
            {
            };
        }

        private function requestFirstPage():void
        {
            var _local_1:int;
            try
            {
                if (this.destroyed)
                {
                    return;
                };
                clearTimeout(this.firstTimer);
                _local_1 = (1100 - (getTimer() - this.listSentAt));
                if (_local_1 > 0)
                {
                    this.firstTimer = setTimeout(this.requestFirstPage, _local_1);
                    return;
                };
                this.sendList(0);
            }
            catch(e:Error)
            {
            };
        }

        private function sendList(_arg_1:int):void
        {
            this.listSentAt = getTimer();
            if (_arg_1 == 0)
            {
                this.pushed = [];
            };
            this.send("mailList", [_arg_1]);
        }

        public function loadBody(_arg_1:Object):void
        {
            var _local_2:int;
            try
            {
                if (((_arg_1 == null) || (!(_arg_1.body == null))))
                {
                    return;
                };
                if (((_arg_1.bodyBusy) && ((getTimer() - int(_arg_1.bodyAt)) < 4000)))
                {
                    return;
                };
                this.bodyWant = _arg_1;
                clearTimeout(this.bodyTimer);
                _local_2 = (300 - (getTimer() - this.lastBodyAt));
                if (_local_2 <= 0)
                {
                    this.flushBody();
                }
                else
                {
                    this.bodyTimer = setTimeout(this.flushBody, _local_2);
                };
            }
            catch(e:Error)
            {
            };
        }

        private function flushBody():void
        {
            var _local_1:Object;
            try
            {
                _local_1 = this.bodyWant;
                this.bodyWant = null;
                if ((((this.destroyed) || (_local_1 == null)) || (!(_local_1.body == null))))
                {
                    return;
                };
                _local_1.bodyBusy = true;
                _local_1.bodyAt = getTimer();
                this.lastBodyAt = _local_1.bodyAt;
                this.send("mailBody", [_local_1.id]);
                this.bodyWaitFor = _local_1;
                clearTimeout(this.bodyWaitTimer);
                this.bodyWaitTimer = setTimeout(this.onBodyWait, 4000);
            }
            catch(e:Error)
            {
            };
        }

        private function onBodyWait():void
        {
            var _local_1:Object;
            try
            {
                _local_1 = this.bodyWaitFor;
                this.bodyWaitFor = null;
                if (((((this.destroyed) || (_local_1 == null)) || (!(_local_1.body == null))) || (!(_local_1.bodyBusy))))
                {
                    return;
                };
                _local_1.bodyBusy = false;
                _local_1.bodyErr = true;
                if (this.window != null)
                {
                    this.window.bodyLoaded(_local_1);
                };
            }
            catch(e:Error)
            {
            };
        }

        public function spaceInfo(m:Object):Object
        {
            var av:Object;
            var items:Array;
            var houseitems:Array;
            var objData:Object;
            var byId:Object;
            var order:Array;
            var a:Object;
            var needBag:int;
            var needMisc:int;
            var needHouse:int;
            var acBag:int;
            var acMisc:int;
            var acHouse:int;
            var idv:int;
            var ownedById:Object;
            var bank:Object;
            var bankAll:Boolean;
            var unsure:Boolean;
            var freeBag:int;
            var freeMisc:int;
            var freeHouse:int;
            var shortParts:Array;
            var useBag:int;
            var useMisc:int;
            var useHouse:int;
            var toBank:int;
            var needParts:Array;
            var text:String;
            var id:int;
            var io:Object;
            var rec:Object;
            var it:Object;
            var owned:Object;
            var ac:Boolean;
            var typeKnown:Boolean;
            var inBank:Object;
            try
            {
                if (((m == null) || (m.att == null)))
                {
                    return ({
                        "ok":true,
                        "text":"",
                        "color":0xBBBBBB
                    });
                };
                av = this.rootClass.world.myAvatar;
                items = ((av.items != null) ? av.items : []);
                houseitems = ((av.houseitems != null) ? av.houseitems : []);
                objData = av.objData;
                byId = {};
                order = [];
                for each (a in m.att)
                {
                    if (!((((a == null) || (a.ok == 1)) || (!(a.t == "item"))) || (a.it == null)))
                    {
                        id = int(a.it.ItemID);
                        if (byId[id] == null)
                        {
                            byId[id] = {
                                "it":a.it,
                                "q":Number(a.q)
                            };
                            order.push(id);
                        }
                        else
                        {
                            byId[id].q = (byId[id].q + Number(a.q));
                        };
                    };
                };
                needBag = 0;
                needMisc = 0;
                needHouse = 0;
                acBag = 0;
                acMisc = 0;
                acHouse = 0;
                ownedById = {};
                if (order.length > 0)
                {
                    for each (io in items)
                    {
                        if (io != null)
                        {
                            ownedById[int(io.ItemID)] = io;
                        };
                    };
                };
                bank = null;
                bankAll = false;
                unsure = false;
                try
                {
                    bank = this.rootClass.world.bankinfo;
                    bankAll = bank.hasRequested(["All"]);
                }
                catch(eB:Error)
                {
                    bank = null;
                };
                for each (idv in order)
                {
                    rec = byId[idv];
                    it = rec.it;
                    owned = ownedById[idv];
                    if (owned != null)
                    {
                        if (((int(it.iStk) > 1) && ((Number(owned.iQty) + rec.q) > Number(it.iStk))))
                        {
                            return ({
                                "ok":false,
                                "text":(((("You can't carry more " + it.sName) + " (max ") + it.iStk) + ")."),
                                "color":16739163
                            });
                        };
                    }
                    else
                    {
                        if (!InvCat.isClass(it))
                        {
                            ac = (int(it.bCoins) == 1);
                            typeKnown = false;
                            try
                            {
                                typeKnown = ((!(bank == null)) && ((bankAll) || (bank.hasRequested([String(it.sType)]))));
                            }
                            catch(eT:Error)
                            {
                                typeKnown = false;
                            };
                            if (((typeKnown) && (bank.isItemInBank(idv))))
                            {
                                inBank = bank.getBankItem(idv);
                                if ((((int(it.iStk) > 1) && (!(inBank == null))) && ((Number(inBank.iQty) + rec.q) > Number(it.iStk))))
                                {
                                    return ({
                                        "ok":false,
                                        "text":(((("You can't carry more " + it.sName) + " (max ") + it.iStk) + ", counting your bank)."),
                                        "color":16739163
                                    });
                                };
                            }
                            else
                            {
                                if (((!(typeKnown)) && (!(ac))))
                                {
                                    unsure = true;
                                };
                                if (InvCat.isHouse(it))
                                {
                                    if (ac)
                                    {
                                        acHouse = (acHouse + 1);
                                    }
                                    else
                                    {
                                        needHouse = (needHouse + 1);
                                    };
                                }
                                else
                                {
                                    if (InvCat.isMisc(it))
                                    {
                                        if (ac)
                                        {
                                            acMisc = (acMisc + 1);
                                        }
                                        else
                                        {
                                            needMisc = (needMisc + 1);
                                        };
                                    }
                                    else
                                    {
                                        if (ac)
                                        {
                                            acBag = (acBag + 1);
                                        }
                                        else
                                        {
                                            needBag = (needBag + 1);
                                        };
                                    };
                                };
                            };
                        };
                    };
                };
                freeBag = (int(objData.iBagSlots) - InvCat.countBag(items));
                freeMisc = (int(objData.iBagSlots) - InvCat.countMisc(items));
                freeHouse = (int(objData.iHouseSlots) - houseitems.length);
                shortParts = [];
                if (((needBag > 0) && (needBag > freeBag)))
                {
                    shortParts.push(this.pluralize((needBag - freeBag), "inventory space"));
                };
                if (((needMisc > 0) && (needMisc > freeMisc)))
                {
                    shortParts.push(this.pluralize((needMisc - freeMisc), "misc space"));
                };
                if (((needHouse > 0) && (needHouse > freeHouse)))
                {
                    shortParts.push(this.pluralize((needHouse - freeHouse), "house space"));
                };
                if (shortParts.length > 0)
                {
                    return ({
                        "ok":unsure,
                        "text":(("Not enough room: free " + shortParts.join(" and ")) + "."),
                        "color":16739163
                    });
                };
                useBag = (needBag + Math.min(acBag, Math.max(0, (freeBag - needBag))));
                useMisc = (needMisc + Math.min(acMisc, Math.max(0, (freeMisc - needMisc))));
                useHouse = (needHouse + Math.min(acHouse, Math.max(0, (freeHouse - needHouse))));
                toBank = (((((acBag + acMisc) + acHouse) - (useBag - needBag)) - (useMisc - needMisc)) - (useHouse - needHouse));
                needParts = [];
                if (useBag > 0)
                {
                    needParts.push(this.pluralize(useBag, "inventory space"));
                };
                if (useMisc > 0)
                {
                    needParts.push(this.pluralize(useMisc, "misc space"));
                };
                if (useHouse > 0)
                {
                    needParts.push(this.pluralize(useHouse, "house space"));
                };
                text = ((needParts.length > 0) ? (("Uses " + needParts.join(" and ")) + ".") : "");
                if (toBank > 0)
                {
                    text = (text + ((((text.length > 0) ? " " : "") + this.pluralize(toBank, "AC item")) + " will go to your bank."));
                };
                return ({
                    "ok":true,
                    "text":text,
                    "color":0xBBBBBB
                });
            }
            catch(e:Error)
            {
                return ({
                    "ok":true,
                    "text":""
                });
            };
        }

        private function pluralize(_arg_1:int, _arg_2:String):String
        {
            return (((_arg_1 + " ") + _arg_2) + ((_arg_1 == 1) ? "" : "s"));
        }

        private function findIndex(_arg_1:*):int
        {
            var _local_2:int;
            while (_local_2 < this.mails.length)
            {
                if (this.mails[_local_2].id == _arg_1)
                {
                    return (_local_2);
                };
                _local_2++;
            };
            return (-1);
        }

        private function onMailList(_arg_1:Object):void
        {
            var _local_2:Array;
            var _local_3:Object;
            var _local_4:Object;
            var _local_5:Boolean;
            var _local_6:Object;
            var _local_7:Object;
            var _local_8:Object;
            var _local_9:Object;
            var _local_10:Object;
            var _local_11:int;
            try
            {
                _local_2 = ((_arg_1.mails != null) ? dropNulls(_arg_1.mails) : []);
                if (int(_arg_1.before) > 0)
                {
                    if (int(_arg_1.before) != this.pageCursor)
                    {
                        this.pageBusy = false;
                        this.pageCursor = 0;
                        return;
                    };
                    this.pageBusy = false;
                    this.pageCursor = 0;
                    if (_arg_1.err)
                    {
                        return;
                    };
                    attachItems(_local_2, _arg_1.items);
                    _local_9 = {};
                    for each (_local_3 in this.mails)
                    {
                        if (_local_3 != null)
                        {
                            _local_9[_local_3.id] = true;
                        };
                    };
                    for each (_local_3 in _local_2)
                    {
                        if (((!(_local_3 == null)) && (!(_local_9[_local_3.id]))))
                        {
                            this.mails.push(_local_3);
                        };
                    };
                    this.mails.sort(newestFirst);
                    this.nextCursor = int(_arg_1.next);
                    this.refresh();
                    return;
                };
                if (_arg_1.err)
                {
                    this.pageBusy = false;
                    this.pageCursor = 0;
                    return;
                };
                attachItems(_local_2, _arg_1.items);
                _local_4 = {};
                for each (_local_3 in _local_2)
                {
                    if (_local_3 != null)
                    {
                        _local_4[_local_3.id] = true;
                    };
                };
                for each (_local_3 in this.pushed)
                {
                    if (((!(_local_3 == null)) && (!(_local_4[_local_3.id]))))
                    {
                        _local_2.unshift(_local_3);
                    };
                };
                this.pushed = [];
                this.pageCursor = 0;
                clearTimeout(this.pageTimer);
                _local_5 = (!(this.firstListDone));
                this.firstListDone = true;
                _local_6 = {};
                _local_7 = {};
                for each (_local_3 in this.mails)
                {
                    if (_local_3 != null)
                    {
                        if (_local_3.body != null)
                        {
                            _local_6[_local_3.id] = _local_3.body;
                        };
                        _local_7[_local_3.id] = _local_3;
                    };
                };
                this.mails = _local_2;
                for each (_local_8 in this.mails)
                {
                    if (_local_8 != null)
                    {
                        if (this.readIds[_local_8.id])
                        {
                            _local_8.read = 1;
                        };
                        if (_local_6[_local_8.id] != null)
                        {
                            _local_8.body = _local_6[_local_8.id];
                        };
                        _local_10 = _local_7[_local_8.id];
                        if (((!(_local_10 == null)) && (_local_10.busy)))
                        {
                            _local_8.busy = _local_10.busy;
                            _local_8.busyAt = _local_10.busyAt;
                            _local_8.busyN = _local_10.busyN;
                            _local_8.claimMsg = _local_10.claimMsg;
                        };
                    };
                };
                this.nextCursor = int(_arg_1.next);
                this.pageBusy = false;
                this.lastList = getTimer();
                if (_local_5)
                {
                    _local_11 = this.unreadCount();
                    if (_local_11 > 0)
                    {
                        this.attention = true;
                        this.showToast("You've got mail!", ((_local_11 == 1) ? "1 new letter from the AQW Team" : (_local_11 + " new letters from the AQW Team")));
                        this.rootClass.chatF.pushMsg("server", (((("You have " + _local_11) + " unread letter") + ((_local_11 == 1) ? "" : "s")) + " in your Mailbox. Click the envelope above your skills to read them."), "SERVER", "", 0);
                    };
                };
                this.refresh();
            }
            catch(e:Error)
            {
            };
        }

        private function onMailNew(_arg_1:Object):void
        {
            var _local_2:Object;
            var _local_3:int;
            var _local_4:Object;
            try
            {
                _local_2 = _arg_1.mail;
                if (_local_2 == null)
                {
                    return;
                };
                attachItems([_local_2], _arg_1.items);
                this.pushed.push(_local_2);
                _local_3 = this.findIndex(_local_2.id);
                if (_local_3 >= 0)
                {
                    _local_4 = this.mails[_local_3];
                    if (((!(_local_4 == null)) && (_local_4.busy)))
                    {
                        _local_2.busy = _local_4.busy;
                        _local_2.busyAt = _local_4.busyAt;
                        _local_2.busyN = _local_4.busyN;
                        _local_2.claimMsg = _local_4.claimMsg;
                    };
                    this.mails[_local_3] = _local_2;
                }
                else
                {
                    this.mails.unshift(_local_2);
                };
                if (((_local_3 < 0) && (this.window == null)))
                {
                    this.attention = true;
                    this.showToast("New letter!", String(_local_2.subj));
                };
                this.refresh();
            }
            catch(e:Error)
            {
            };
        }

        private function onMailClaim(_arg_1:Object):void
        {
            var _local_2:int;
            var _local_3:Object;
            var _local_4:int;
            var _local_5:Array;
            var _local_6:Array;
            var _local_7:Array;
            try
            {
                _local_2 = this.findIndex(_arg_1.id);
                if (_local_2 < 0)
                {
                    return;
                };
                _local_3 = this.mails[_local_2];
                _local_3.busy = false;
                if (_arg_1.busy == 1)
                {
                    this.refresh();
                    return;
                };
                _local_5 = ((_arg_1.got != null) ? _arg_1.got : []);
                _local_6 = ((_arg_1.skip != null) ? _arg_1.skip : []);
                _local_4 = 0;
                while (_local_4 < _local_5.length)
                {
                    if (((!(_local_3.att == null)) && (!(_local_3.att[_local_5[_local_4]] == null))))
                    {
                        _local_3.att[_local_5[_local_4]].ok = 1;
                    };
                    _local_4++;
                };
                _local_4 = 0;
                while (_local_4 < _local_6.length)
                {
                    if (((!(_local_3.att == null)) && (!(_local_3.att[_local_6[_local_4]] == null))))
                    {
                        _local_3.att[_local_6[_local_4]].ok = 1;
                        _local_3.att[_local_6[_local_4]].skip = 1;
                    };
                    _local_4++;
                };
                if (((_arg_1.claimed == 1) && (!(_local_3.att == null))))
                {
                    _local_4 = 0;
                    while (_local_4 < _local_3.att.length)
                    {
                        if (_local_3.att[_local_4] != null)
                        {
                            _local_3.att[_local_4].ok = 1;
                        };
                        _local_4++;
                    };
                };
                if (this.window != null)
                {
                    this.window.claimDone(_local_3, _local_5);
                    this.window.refreshRows();
                };
                this.refreshBadge();
                if (((!(_arg_1.ok == 1)) && (!(_arg_1.msg == null))))
                {
                    _local_3.claimMsg = String(_arg_1.msg);
                    try
                    {
                        this.rootClass.chatF.pushMsg("warning", _local_3.claimMsg, "SERVER", "", 0);
                    }
                    catch(e1:Error)
                    {
                    };
                }
                else
                {
                    if (_arg_1.ok == 1)
                    {
                        try
                        {
                            this.rootClass.chatF.pushMsg("server", (('Rewards claimed from "' + _local_3.subj) + '".'), "SERVER", "", 0);
                        }
                        catch(e2:Error)
                        {
                        };
                    };
                };
                _local_7 = ((_arg_1.notes != null) ? _arg_1.notes : []);
                _local_4 = 0;
                while (_local_4 < _local_7.length)
                {
                    try
                    {
                        this.rootClass.chatF.pushMsg("warning", String(_local_7[_local_4]), "SERVER", "", 0);
                    }
                    catch(e3:Error)
                    {
                    };
                    _local_4++;
                };
            }
            catch(e:Error)
            {
            };
        }

        private function onMailBody(_arg_1:Object):void
        {
            var _local_2:int;
            var _local_3:Object;
            try
            {
                _local_2 = this.findIndex(_arg_1.id);
                if (_local_2 < 0)
                {
                    return;
                };
                _local_3 = this.mails[_local_2];
                if (_local_3.body != null)
                {
                    return;
                };
                _local_3.bodyBusy = false;
                if (this.bodyWaitFor === _local_3)
                {
                    this.bodyWaitFor = null;
                    clearTimeout(this.bodyWaitTimer);
                };
                if (_arg_1.err)
                {
                    _local_3.bodyErr = true;
                }
                else
                {
                    if (_arg_1.gone)
                    {
                        _local_3.bodyGone = true;
                    }
                    else
                    {
                        _local_3.body = ((_arg_1.body != null) ? String(_arg_1.body) : "");
                    };
                };
                if (this.window != null)
                {
                    this.window.bodyLoaded(_local_3);
                };
            }
            catch(e:Error)
            {
            };
        }

        private function send(_arg_1:String, _arg_2:Array):void
        {
            try
            {
                this.rootClass.sfc.sendXtMessage("zm", _arg_1, _arg_2, "str", this.rootClass.world.curRoom);
            }
            catch(e:Error)
            {
            };
        }

        private function refresh():void
        {
            try
            {
                this.refreshBadge();
                if (this.window != null)
                {
                    this.window.refresh();
                };
            }
            catch(e:Error)
            {
            };
        }

        private function refreshBadge():void
        {
            var _local_1:int;
            try
            {
                if (this.hudBtn == null)
                {
                    return;
                };
                _local_1 = this.unreadCount();
                if (_local_1 == 0)
                {
                    this.attention = false;
                };
                this.applyMode();
                this.drawHud();
                if (((this.attention) && (_local_1 > 0)))
                {
                    this.startPulse();
                }
                else
                {
                    this.stopPulse();
                };
            }
            catch(e:Error)
            {
            };
        }

        private function buildHud():void
        {
            var uiC:MovieClip;
            try
            {
                this.hudBtn = new Sprite();
                this.hudBtn.buttonMode = true;
                this.hudBtn.mouseChildren = false;
                this.hudBg = new Shape();
                this.hudGloss = new Shape();
                this.hudEnvelope = new Shape();
                this.hudBadge = new Sprite();
                this.hudBtn.addChild(this.hudBg);
                this.hudBtn.addChild(this.hudGloss);
                this.hudBtn.addChild(this.hudEnvelope);
                this.hudBtn.addChild(this.hudBadge);
                this.hudBtn.visible = (!(this.uiHidden()));
                this.applyMode();
                this.drawHud();
                this.hudBtn.addEventListener(MouseEvent.ROLL_OVER, this.onHudOver, false, 0, true);
                this.hudBtn.addEventListener(MouseEvent.ROLL_OUT, this.onHudOut, false, 0, true);
                this.hudBtn.addEventListener(MouseEvent.CLICK, this.onHudClick, false, 0, true);
                this.hudBtn.addEventListener(MouseEvent.MOUSE_DOWN, this.onHudDown, false, 0, true);
                this.hudBtn.addEventListener(MouseEvent.MOUSE_UP, this.onHudUp, false, 0, true);
                uiC = this.rootClass.ui;
                try
                {
                    if (uiC.mcInterface != null)
                    {
                        uiC.addChildAt(this.hudBtn, (uiC.getChildIndex(uiC.mcInterface) + 1));
                    }
                    else
                    {
                        uiC.addChild(this.hudBtn);
                    };
                }
                catch(eIdx:Error)
                {
                    uiC.addChild(hudBtn);
                };
            }
            catch(e:Error)
            {
            };
        }

        private function uiHidden():Boolean
        {
            try
            {
                return (Boolean(this.rootClass.litePreference.data.bHideUI));
            }
            catch(e:Error)
            {
            };
            return (false);
        }

        public function applyUIHidden():void
        {
            var _local_1:Boolean;
            try
            {
                _local_1 = this.uiHidden();
                if (this.hudBtn != null)
                {
                    this.hudBtn.visible = (!(_local_1));
                };
                if (_local_1)
                {
                    this.removeToast();
                };
                this.placeHud();
            }
            catch(e:Error)
            {
            };
        }

        public function placeHud():void
        {
            var _local_1:Rectangle;
            try
            {
                if ((((this.hudBtn == null) || (!(this.hudMode == "portrait"))) || (this.moving)))
                {
                    return;
                };
                _local_1 = hudSlot(this.rootClass);
                this.hudBtn.scaleX = (this.hudBtn.scaleY = (_local_1.width / (PR * 2)));
                this.hudBtn.x = _local_1.x;
                this.hudBtn.y = _local_1.y;
            }
            catch(e:Error)
            {
            };
        }

        private function bubbleMode():Boolean
        {
            return ((this.hudMode == "portrait") && (!(this.moving)));
        }

        private function applyMode():void
        {
            var _local_1:String;
            var _local_2:Boolean;
            try
            {
                _local_1 = ((this.attention) ? "center" : "portrait");
                if (((_local_1 == this.hudMode) || (this.hudBtn == null)))
                {
                    return;
                };
                _local_2 = ((this.hudMode == "center") && (_local_1 == "portrait"));
                this.hudMode = _local_1;
                this.hudBtn.removeEventListener(Event.ENTER_FRAME, this.onMoveFrame);
                this.hudBtn.scaleX = (this.hudBtn.scaleY = 1);
                this.moving = _local_2;
                if (_local_2)
                {
                    this.moveT0 = getTimer();
                    this.restSlot = hudSlot(this.rootClass);
                    this.hudBtn.x = CX;
                    this.hudBtn.y = CY;
                    this.hudBtn.addEventListener(Event.ENTER_FRAME, this.onMoveFrame, false, 0, true);
                }
                else
                {
                    if (_local_1 == "center")
                    {
                        this.hudBtn.x = CX;
                        this.hudBtn.y = CY;
                    };
                };
                this.drawHud();
                if (((!(_local_2)) && (_local_1 == "portrait")))
                {
                    this.placeHud();
                };
            }
            catch(e:Error)
            {
            };
        }

        private function onMoveFrame(_arg_1:Event):void
        {
            var _local_2:Number;
            var _local_3:Number;
            try
            {
                _local_2 = Math.min(1, ((getTimer() - this.moveT0) / 450));
                _local_3 = (1 - (((1 - _local_2) * (1 - _local_2)) * (1 - _local_2)));
                this.hudBtn.scaleX = (this.hudBtn.scaleY = (1 + (((this.restSlot.width / 36) - 1) * _local_3)));
                this.hudBtn.x = (CX + ((this.restSlot.x - CX) * _local_3));
                this.hudBtn.y = (CY + ((this.restSlot.y - CY) * _local_3));
                if (_local_2 >= 1)
                {
                    this.hudBtn.removeEventListener(Event.ENTER_FRAME, this.onMoveFrame);
                    this.moving = false;
                    this.drawHud();
                    this.placeHud();
                };
            }
            catch(err:Error)
            {
            };
        }

        private function drawHud():void
        {
            this.drawHudBg(this.hudPressed);
            this.drawEnvelope();
            this.drawBadge();
            try
            {
                if (this.bubbleMode())
                {
                    TouchTargets.unpad(this.hudBtn);
                }
                else
                {
                    TouchTargets.pad(this.hudBtn);
                };
            }
            catch(e:Error)
            {
            };
        }

        private function ringPlate():DisplayObject
        {
            var _local_1:DisplayObject;
            if (this.ringArt != null)
            {
                return (this.ringArt);
            };
            try
            {
                _local_1 = (new ((getDefinitionByName("UIRingPlate") as Class))() as DisplayObject);
                if (((!(_local_1 == null)) && (!(this.hudBtn == null))))
                {
                    this.hudBtn.addChildAt(_local_1, 0);
                    this.ringArt = _local_1;
                };
            }
            catch(e:Error)
            {
            };
            return (this.ringArt);
        }

        private function drawHudBg(_arg_1:Boolean):void
        {
            var _local_2:Graphics;
            var _local_3:Matrix;
            var _local_4:Graphics;
            var _local_5:DisplayObject;
            var _local_6:Rectangle;
            var _local_7:Number;
            try
            {
                _local_2 = this.hudBg.graphics;
                _local_2.clear();
                if (this.ringArt != null)
                {
                    this.ringArt.visible = false;
                };
                _local_3 = new Matrix();
                if (this.bubbleMode())
                {
                    this.hudGloss.graphics.clear();
                    _local_5 = this.ringPlate();
                    if (_local_5 != null)
                    {
                        _local_5.scaleX = (_local_5.scaleY = 1);
                        _local_6 = _local_5.getBounds(_local_5);
                        if (((_local_6.width > 0) && (_local_6.height > 0)))
                        {
                            _local_7 = ((PR * 2) / Math.max(_local_6.width, _local_6.height));
                            _local_5.scaleX = (_local_5.scaleY = _local_7);
                            _local_5.x = (-(_local_6.x) * _local_7);
                            _local_5.y = (-(_local_6.y) * _local_7);
                            _local_5.transform.colorTransform = ((_arg_1) ? PRESSED_CT : PLAIN_CT);
                            _local_5.visible = true;
                            return;
                        };
                    };
                    _local_2.beginFill(1973786);
                    _local_2.drawCircle(PR, PR, PR);
                    _local_2.endFill();
                    _local_3.createGradientBox((PR * 2), (PR * 2), (Math.PI / 2), 0, 0);
                    _local_2.lineStyle(1.5, 12170138, 1, true);
                    _local_2.beginGradientFill(GradientType.LINEAR, ((_arg_1) ? [2500132, 789515] : [4868678, 1644823]), [1, 1], [0, 0xFF], _local_3);
                    _local_2.drawCircle(PR, PR, (PR - 2.5));
                    _local_2.endFill();
                    return;
                };
                _local_3.createGradientBox(36, 36, (Math.PI / 2), 0, 0);
                _local_2.lineStyle(1, 0x6A6A6A, 1, true);
                _local_2.beginGradientFill(GradientType.LINEAR, ((_arg_1) ? [0x262626, 526344] : [0x4A4A4A, 0x151515]), [1, 1], [0, 0xFF], _local_3);
                _local_2.drawRoundRect(0, 0, 36, 36, 20, 20);
                _local_2.endFill();
                _local_4 = this.hudGloss.graphics;
                _local_4.clear();
                _local_4.beginFill(0xFFFFFF, ((_arg_1) ? 0.04 : 0.1));
                _local_4.drawRoundRect(0, 0, 36, (36 * 0.45), 20, 20);
                _local_4.endFill();
            }
            catch(e:Error)
            {
            };
        }

        private function drawEnvelope():void
        {
            var _local_1:Graphics;
            try
            {
                _local_1 = this.hudEnvelope.graphics;
                _local_1.clear();
                if (this.bubbleMode())
                {
                    MailArt.envelope(_local_1, 5, 7, 12, 8.5, false, (this.unreadCount() > 0));
                }
                else
                {
                    MailArt.envelope(_local_1, 7, 10, 22, 16, false, (this.unreadCount() > 0));
                };
            }
            catch(e:Error)
            {
            };
        }

        private function drawBadge():void
        {
            var _local_1:Graphics;
            var _local_2:int;
            var _local_3:Boolean;
            var _local_4:TextField;
            var _local_5:Number;
            var _local_6:Number;
            var _local_7:Number;
            var _local_8:Number;
            var _local_9:Matrix;
            try
            {
                _local_1 = this.hudBadge.graphics;
                _local_1.clear();
                while (this.hudBadge.numChildren > 0)
                {
                    this.hudBadge.removeChildAt(0);
                };
                _local_2 = this.unreadCount();
                _local_3 = this.bubbleMode();
                if (_local_2 > 0)
                {
                    _local_4 = MailArt.tf(((_local_3) ? 8 : 10), 0xFFFFFF, true);
                    _local_4.text = ((_local_2 > 9) ? "9+" : String(_local_2));
                    _local_4.filters = this.badgeGlow;
                    _local_5 = ((_local_3) ? 11 : 15);
                    _local_6 = Math.max(_local_5, (Math.ceil(_local_4.textWidth) + ((_local_3) ? 5 : 7)));
                    _local_7 = (((_local_3) ? 25.5 : 41.5) - _local_6);
                    _local_8 = (((_local_3) ? 3 : 4) - (_local_5 / 2));
                    _local_9 = new Matrix();
                    _local_9.createGradientBox(_local_6, _local_5, (Math.PI / 2), _local_7, _local_8);
                    _local_1.lineStyle(1, 3803658, 1, true);
                    _local_1.beginGradientFill(GradientType.LINEAR, [15022389, 12000284], [1, 1], [0, 0xFF], _local_9);
                    _local_1.drawRoundRect(_local_7, _local_8, _local_6, _local_5, _local_5, _local_5);
                    _local_1.endFill();
                    _local_4.x = Math.round((_local_7 + ((_local_6 - _local_4.width) / 2)));
                    _local_4.y = Math.round((_local_8 + ((_local_5 - _local_4.height) / 2)));
                    this.hudBadge.addChild(_local_4);
                }
                else
                {
                    if (this.anyHasRewards())
                    {
                        _local_1.lineStyle(1, 0x5A3A00, 1, true);
                        _local_1.beginFill(MailArt.GOLD);
                        _local_1.drawCircle(((_local_3) ? 19 : 32), ((_local_3) ? 4 : 5), ((_local_3) ? 3.5 : 5));
                        _local_1.endFill();
                    };
                };
            }
            catch(e:Error)
            {
            };
        }

        private function anyHasRewards():Boolean
        {
            var _local_1:Object;
            for each (_local_1 in this.mails)
            {
                if (this.hasRewards(_local_1))
                {
                    return (true);
                };
            };
            return (false);
        }

        private function startPulse():void
        {
            try
            {
                if (((this.pulseActive) || (this.hudBtn == null)))
                {
                    return;
                };
                this.pulseActive = true;
                this.pulseT0 = getTimer();
                this.pulseLastA = -1;
                this.hudBtn.addEventListener(Event.ENTER_FRAME, this.onPulseFrame, false, 0, true);
            }
            catch(e:Error)
            {
            };
        }

        private function stopPulse():void
        {
            try
            {
                if (!this.pulseActive)
                {
                    return;
                };
                this.pulseActive = false;
                if (this.hudBtn != null)
                {
                    this.hudBtn.removeEventListener(Event.ENTER_FRAME, this.onPulseFrame);
                    this.applyHoverGlow();
                };
            }
            catch(e:Error)
            {
            };
        }

        private function onPulseFrame(_arg_1:Event):void
        {
            var _local_2:Number;
            var _local_3:Number;
            var _local_4:Number;
            try
            {
                if (((this.hudBtn.stage == null) || (!(this.hudBtn.visible))))
                {
                    return;
                };
                this.pulseSkip = (!(this.pulseSkip));
                if (this.pulseSkip)
                {
                    return;
                };
                _local_2 = ((getTimer() - this.pulseT0) / 1600);
                _local_3 = ((Math.sin(((_local_2 * Math.PI) * 2)) + 1) / 2);
                _local_4 = ((this.hudHover) ? 0.95 : (Math.round(((0.25 + (_local_3 * 0.6)) * 20)) / 20));
                if (_local_4 == this.pulseLastA)
                {
                    return;
                };
                this.pulseLastA = _local_4;
                this.pulseGlow.alpha = _local_4;
                this.pulseFilters[0] = this.pulseGlow;
                this.hudBtn.filters = this.pulseFilters;
            }
            catch(err:Error)
            {
            };
        }

        private function applyHoverGlow():void
        {
            if (((this.hudBtn == null) || (this.pulseActive)))
            {
                return;
            };
            this.hudBtn.filters = ((this.hudHover) ? [this.hoverGlow] : []);
        }

        private function onHudDown(_arg_1:MouseEvent):void
        {
            try
            {
                this.hudPressed = true;
                this.drawHudBg(true);
            }
            catch(err:Error)
            {
            };
        }

        private function onHudUp(_arg_1:MouseEvent):void
        {
            try
            {
                if (!this.hudPressed)
                {
                    return;
                };
                this.hudPressed = false;
                this.drawHudBg(false);
            }
            catch(err:Error)
            {
            };
        }

        private function onHudOver(_arg_1:MouseEvent):void
        {
            var _local_2:int;
            try
            {
                this.hudHover = true;
                this.applyHoverGlow();
                _local_2 = this.unreadCount();
                this.rootClass.ui.ToolTip.openWith({"str":((_local_2 > 0) ? (("Mailbox (" + _local_2) + " unread)") : "Mailbox")});
            }
            catch(err:Error)
            {
            };
        }

        private function onHudOut(_arg_1:MouseEvent):void
        {
            try
            {
                this.hudHover = false;
                this.hudPressed = false;
                this.drawHudBg(false);
                this.applyHoverGlow();
                this.rootClass.ui.ToolTip.close();
            }
            catch(err:Error)
            {
            };
        }

        private function onHudClick(_arg_1:MouseEvent):void
        {
            try
            {
                this.rootClass.ui.ToolTip.close();
                if (this.window != null)
                {
                    this.closeWindow();
                }
                else
                {
                    this.openWindow();
                };
            }
            catch(err:Error)
            {
            };
        }

        private function showToast(title:String, line:String):void
        {
            var g:Graphics;
            var env:Shape;
            var tTitle:TextField;
            var tLine:TextField;
            var closeBtn:Sprite;
            var tClose:TextField;
            var uiC:MovieClip;
            try
            {
                this.removeToast();
                if (this.uiHidden())
                {
                    return;
                };
                this.toastSprite = new Sprite();
                g = this.toastSprite.graphics;
                g.lineStyle(2, TRIM, 1, true);
                g.beginFill(1314827, 0.95);
                g.drawRoundRect(0, 0, 250, 54, 20, 20);
                g.moveTo(115, 54);
                g.lineTo(125, 64);
                g.lineTo(135, 54);
                g.lineTo(115, 54);
                g.endFill();
                env = new Shape();
                MailArt.envelope(env.graphics, 12, 16, 30, 20, false, true);
                this.toastSprite.addChild(env);
                tTitle = MailArt.tf(14, 16767083, true);
                tTitle.text = title;
                tTitle.x = 52;
                tTitle.y = 8;
                this.toastSprite.addChild(tTitle);
                tLine = MailArt.tf(11, 0xE8E8E8, false);
                tLine.text = line;
                MailArt.cover(tLine);
                tLine.x = 52;
                tLine.y = 28;
                MailArt.fit(tLine, 180);
                this.toastSprite.addChild(tLine);
                closeBtn = new Sprite();
                closeBtn.mouseChildren = false;
                closeBtn.buttonMode = true;
                closeBtn.graphics.beginFill(0, 0);
                closeBtn.graphics.drawRect(-6, -6, 24, 24);
                closeBtn.graphics.endFill();
                tClose = MailArt.tf(14, 0xAAAAAA, true);
                tClose.text = "×";
                closeBtn.addChild(tClose);
                closeBtn.x = 232;
                closeBtn.y = 2;
                closeBtn.addEventListener(MouseEvent.ROLL_OVER, this.onToastCloseOver, false, 0, true);
                closeBtn.addEventListener(MouseEvent.ROLL_OUT, this.onToastCloseOut, false, 0, true);
                closeBtn.addEventListener(MouseEvent.CLICK, this.onToastCloseClick, false, 0, true);
                this.toastCloseTF = tClose;
                this.toastSprite.addChild(closeBtn);
                this.toastSprite.addEventListener(MouseEvent.CLICK, this.onToastBodyClick, false, 0, true);
                this.toastSprite.addEventListener(MouseEvent.ROLL_OVER, this.onToastOver, false, 0, true);
                this.toastSprite.addEventListener(MouseEvent.ROLL_OUT, this.onToastOut, false, 0, true);
                this.toastSprite.buttonMode = true;
                this.toastFinalX = ((CX + 18) - 125);
                this.toastSprite.x = this.toastFinalX;
                this.toastSprite.y = (TOAST_Y + 12);
                this.toastSprite.alpha = 0;
                this.toastState = "enter";
                this.toastPhase = 0;
                this.toastLastTick = getTimer();
                this.toastHover = false;
                uiC = this.rootClass.ui;
                try
                {
                    uiC.addChildAt(this.toastSprite, (uiC.getChildIndex(this.hudBtn) + 1));
                }
                catch(eIdx:Error)
                {
                    uiC.addChild(toastSprite);
                };
                this.toastSprite.addEventListener(Event.ENTER_FRAME, this.onToastFrame, false, 0, true);
            }
            catch(e:Error)
            {
            };
        }

        private function removeToast():void
        {
            try
            {
                if (this.toastSprite == null)
                {
                    return;
                };
                this.toastSprite.removeEventListener(Event.ENTER_FRAME, this.onToastFrame);
                if (this.toastSprite.parent != null)
                {
                    this.toastSprite.parent.removeChild(this.toastSprite);
                };
            }
            catch(e:Error)
            {
            };
            this.toastSprite = null;
            this.toastCloseTF = null;
        }

        private function onToastFrame(_arg_1:Event):void
        {
            var _local_2:int;
            var _local_3:int;
            var _local_4:Number;
            var _local_5:Number;
            try
            {
                _local_2 = getTimer();
                _local_3 = (_local_2 - this.toastLastTick);
                this.toastLastTick = _local_2;
                if (this.toastState == "enter")
                {
                    this.toastPhase = (this.toastPhase + _local_3);
                    _local_4 = Math.min(1, (this.toastPhase / 250));
                    this.toastSprite.y = (TOAST_Y + (12 * (1 - _local_4)));
                    this.toastSprite.alpha = _local_4;
                    if (_local_4 >= 1)
                    {
                        this.toastState = "hold";
                        this.toastPhase = 0;
                    };
                }
                else
                {
                    if (this.toastState == "hold")
                    {
                        if (!this.toastHover)
                        {
                            this.toastPhase = (this.toastPhase + _local_3);
                            if (this.toastPhase >= 12000)
                            {
                                this.toastState = "fadeout";
                                this.toastPhase = 0;
                            };
                        };
                    }
                    else
                    {
                        if (this.toastState == "fadeout")
                        {
                            this.toastPhase = (this.toastPhase + _local_3);
                            _local_5 = Math.min(1, (this.toastPhase / 300));
                            this.toastSprite.alpha = (1 - _local_5);
                            if (_local_5 >= 1)
                            {
                                this.removeToast();
                            };
                        };
                    };
                };
            }
            catch(err:Error)
            {
            };
        }

        private function onToastBodyClick(_arg_1:MouseEvent):void
        {
            try
            {
                this.openWindow();
            }
            catch(err:Error)
            {
            };
        }

        private function onToastCloseClick(_arg_1:MouseEvent):void
        {
            try
            {
                _arg_1.stopPropagation();
                this.removeToast();
            }
            catch(err:Error)
            {
            };
        }

        private function onToastCloseOver(_arg_1:MouseEvent):void
        {
            try
            {
                if (this.toastCloseTF != null)
                {
                    this.toastCloseTF.textColor = 0xFFFFFF;
                };
            }
            catch(err:Error)
            {
            };
        }

        private function onToastCloseOut(_arg_1:MouseEvent):void
        {
            try
            {
                if (this.toastCloseTF != null)
                {
                    this.toastCloseTF.textColor = 0xAAAAAA;
                };
            }
            catch(err:Error)
            {
            };
        }

        private function onToastOver(_arg_1:MouseEvent):void
        {
            this.toastHover = true;
        }

        private function onToastOut(_arg_1:MouseEvent):void
        {
            this.toastHover = false;
        }


    }
}//package liteAssets.draw

