// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.draw.monsterDrops

package liteAssets.draw
{
    import flash.display.Sprite;
    import flash.filters.GlowFilter;
    import flash.display.MovieClip;
    import flash.text.TextField;
    import liteAssets.mobile.TouchScroll;
    import flash.display.Shape;
    import flash.text.TextFormat;
    import flash.display.DisplayObject;
    import flash.geom.Rectangle;
    import flash.events.Event;
    import flash.events.MouseEvent;
    import flash.geom.Point;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import liteAssets.mobile.*;
    import flash.text.*;
    import flash.net.*;
    import flash.utils.*;
    import flash.filters.*;

    public class monsterDrops extends Sprite 
    {

        private static const PANEL_W:int = 340;
        private static const PANEL_H:int = 420;
        private static const TITLE_H:int = 28;
        private static const SCROLLBAR_W:int = 8;
        private static const VIEW_X:int = 10;
        private static const VIEW_Y:int = 36;
        private static const VIEW_W:int = 310;
        private static const VIEW_H:int = 374;
        private static const BASE_ROW_H:int = 30;
        private static const ICON_SIZE:int = 20;
        private static const WHEEL_STEP:int = 30;
        private static const MIN_THUMB:int = 24;
        private static const RATE_W:int = 104;
        private static const CHECK_X_NUDGE:int = 10;
        private static const PREVIEW_W:int = 210;
        private static const EXPANDED_W:int = (PANEL_W + PREVIEW_W);//550
        private static const PV_X:int = (PANEL_W + 12);//352
        private static const PV_Y:int = (TITLE_H + 12);//40
        private static const PV_W:int = (PREVIEW_W - 24);//186
        private static const PV_H:int = 300;
        private static const BTN_Y:int = (PANEL_H - 44);//376
        private static const BTN_H:int = 26;
        private static const WHITE_GLOW:GlowFilter = new GlowFilter(0xFFFFFF, 1, 8, 8, 2, 1, false, false);

        private var rootClass:MovieClip;
        private var MonMapID:*;
        private var monName:String;
        private var titleTF:TextField;
        private var dragBar:Sprite;
        private var drag:HudDrag;
        private var touch:TouchScroll;
        private var statusTF:TextField;
        private var closeBtn:Sprite;
        private var closeTF:TextField;
        private var contentHost:Sprite;
        private var content:Sprite;
        private var contentMask:Shape;
        private var scrollBar:Sprite;
        private var track:Sprite;
        private var thumb:Sprite;
        private var itemCount:int = 0;
        private var contentHeight:Number = 0;
        private var maxScroll:Number = 0;
        private var dragging:Boolean = false;
        private var dragStartMouseY:Number = 0;
        private var dragStartThumbY:Number = 0;
        private var expanded:Boolean = false;
        private var selectedRow:DropRow;
        private var previewItem:Object;
        private var assetLoader:*;
        private var previewHeaderTF:TextField;
        private var previewHost:MovieClip;
        private var previewMask:Shape;
        private var prevCloseBtn:Sprite;
        private var prevCloseTF:TextField;
        private var tryBtn:Sprite;
        private var tryTF:TextField;
        private var wikiBtn:Sprite;
        private var wikiTF:TextField;
        private var tryW:Number = 0;
        private var wikiW:Number = 0;
        private var sLinkArmor:String = "";
        private var sLinkCape:String = "";
        private var sLinkHelm:String = "";
        private var sLinkPet:String = "";
        private var sLinkWeapon:String = "";
        private var sLinkMisc:String = "";

        public function monsterDrops(_arg_1:MovieClip, _arg_2:*, _arg_3:String)
        {
            this.rootClass = _arg_1;
            this.MonMapID = _arg_2;
            this.monName = ((_arg_3 != null) ? _arg_3 : "Monster");
            this.name = "monsterDropsPanel";
            var _local_4:* = this.rootClass.ui.getChildByName("monsterDropsPanel");
            if ((((!(_local_4 == null)) && (!(_local_4 == this))) && (_local_4 is monsterDrops)))
            {
                (_local_4 as monsterDrops).fClose();
            };
            this.buildChrome();
            this.touch = TouchScroll.attach(this.contentHost, this.touchGet, this.touchSet, this.touchMax);
            addEventListener(Event.ADDED_TO_STAGE, this.onAddedToStage, false, 0, true);
            addEventListener(Event.REMOVED_FROM_STAGE, this.onRemovedFromStage, false, 0, true);
            this.closeBtn.addEventListener(MouseEvent.CLICK, this.onCloseClick, false, 0, true);
            this.closeBtn.addEventListener(MouseEvent.ROLL_OVER, this.onCloseOver, false, 0, true);
            this.closeBtn.addEventListener(MouseEvent.ROLL_OUT, this.onCloseOut, false, 0, true);
            this.thumb.addEventListener(MouseEvent.MOUSE_DOWN, this.onThumbDown, false, 0, true);
            this.track.addEventListener(MouseEvent.MOUSE_DOWN, this.onTrackDown, false, 0, true);
            this.x = ((960 - PANEL_W) / 2);
            this.y = ((550 - PANEL_H) / 2);
            this.drag = new HudDrag(this, this.rootClass, "posMonDrops", {
                "handle":this.dragBar,
                "measure":this.frameBounds
            });
            this.rootClass.sfc.sendXtMessage("zm", "getMonsterDrops", [this.MonMapID], "str", this.rootClass.world.curRoom);
        }

        private function makeTF(_arg_1:int, _arg_2:uint, _arg_3:Boolean, _arg_4:String):TextFormat
        {
            var _local_5:TextFormat = MailArt.fmt(_arg_1, _arg_2, _arg_3);
            _local_5.align = _arg_4;
            return (_local_5);
        }

        private function newTF(_arg_1:int, _arg_2:uint, _arg_3:Boolean, _arg_4:String):TextField
        {
            var _local_5:TextField = new TextField();
            _local_5.embedFonts = MailArt.embedded();
            if (_local_5.embedFonts)
            {
                _local_5.antiAliasType = AntiAliasType.ADVANCED;
            };
            _local_5.defaultTextFormat = this.makeTF(_arg_1, _arg_2, _arg_3, _arg_4);
            return (_local_5);
        }

        private function drawFrame(_arg_1:int):void
        {
            graphics.clear();
            graphics.lineStyle(1, 0x333333, 1);
            graphics.beginFill(0, 0.88);
            graphics.drawRect(0, 0, _arg_1, PANEL_H);
            graphics.endFill();
            graphics.lineStyle(0, 0, 0);
            graphics.beginFill(0x1A1A1A, 1);
            graphics.drawRect(1, 1, (_arg_1 - 2), TITLE_H);
            graphics.endFill();
            if (_arg_1 > PANEL_W)
            {
                graphics.beginFill(0x333333, 1);
                graphics.drawRect(PANEL_W, 1, 1, (PANEL_H - 2));
                graphics.endFill();
            };
        }

        private function buildChrome():void
        {
            this.drawFrame(PANEL_W);
            this.titleTF = this.newTF(14, 0xFFFFFF, true, "left");
            this.titleTF.selectable = false;
            this.titleTF.mouseEnabled = false;
            this.titleTF.x = 10;
            this.titleTF.y = 5;
            this.titleTF.width = (PANEL_W - 44);
            this.titleTF.height = 20;
            this.titleTF.text = (this.monName + " - Drops");
            MailArt.cover(this.titleTF);
            this.dragBar = new Sprite();
            this.dragBar.graphics.beginFill(0, 0);
            this.dragBar.graphics.drawRect(0, 0, (PANEL_W - 30), 28);
            this.dragBar.graphics.endFill();
            addChild(this.dragBar);
            addChild(this.titleTF);
            this.closeBtn = new Sprite();
            this.closeBtn.graphics.beginFill(0, 0.5);
            this.closeBtn.graphics.drawRect(0, 0, 18, 18);
            this.closeBtn.graphics.endFill();
            this.closeTF = this.newTF(14, 0xFFFFFF, true, "center");
            this.closeTF.selectable = false;
            this.closeTF.mouseEnabled = false;
            this.closeTF.width = 18;
            this.closeTF.height = 20;
            this.closeTF.y = -1;
            this.closeTF.text = "X";
            this.closeBtn.addChild(this.closeTF);
            this.closeBtn.x = (PANEL_W - 24);
            this.closeBtn.y = 5;
            this.closeBtn.buttonMode = true;
            this.closeBtn.mouseChildren = false;
            addChild(this.closeBtn);
            this.contentHost = new Sprite();
            this.contentHost.x = VIEW_X;
            this.contentHost.y = VIEW_Y;
            addChild(this.contentHost);
            this.content = new Sprite();
            this.contentHost.addChild(this.content);
            this.contentMask = new Shape();
            this.contentMask.graphics.beginFill(0xFFFFFF, 1);
            this.contentMask.graphics.drawRect(0, 0, VIEW_W, VIEW_H);
            this.contentMask.graphics.endFill();
            this.contentHost.addChild(this.contentMask);
            this.content.mask = this.contentMask;
            this.scrollBar = new Sprite();
            this.scrollBar.x = ((VIEW_X + VIEW_W) + 2);
            this.scrollBar.y = VIEW_Y;
            this.track = new Sprite();
            this.track.graphics.beginFill(0xFFFFFF, 0.08);
            this.track.graphics.drawRect(0, 0, SCROLLBAR_W, VIEW_H);
            this.track.graphics.endFill();
            this.scrollBar.addChild(this.track);
            this.thumb = new Sprite();
            this.thumb.graphics.beginFill(0xFFFFFF, 0.3);
            this.thumb.graphics.drawRect(0, 0, SCROLLBAR_W, MIN_THUMB);
            this.thumb.graphics.endFill();
            this.thumb.buttonMode = true;
            this.scrollBar.addChild(this.thumb);
            this.scrollBar.visible = false;
            addChild(this.scrollBar);
            this.statusTF = this.newTF(12, 0xDDDDDD, false, "center");
            this.statusTF.selectable = false;
            this.statusTF.mouseEnabled = false;
            this.statusTF.width = VIEW_W;
            this.statusTF.height = 40;
            this.statusTF.x = VIEW_X;
            this.statusTF.y = (VIEW_Y + 24);
            this.statusTF.text = "Loading drops...";
            addChild(this.statusTF);
        }

        public function populate(_arg_1:Object):void
        {
            var _local_3:*;
            var _local_6:DropRow;
            if (_arg_1 == null)
            {
                return;
            };
            if (_arg_1.MonMapID != this.MonMapID)
            {
                return;
            };
            while (this.content.numChildren > 0)
            {
                this.content.removeChildAt(0);
            };
            if (this.statusTF.parent != null)
            {
                removeChild(this.statusTF);
            };
            this.selectedRow = null;
            var _local_2:Array = [];
            for (_local_3 in _arg_1.items)
            {
                _local_2.push(_arg_1.items[_local_3]);
            };
            this.itemCount = _local_2.length;
            this.titleTF.text = (((this.monName + " - Drops (") + this.itemCount) + ")");
            MailArt.cover(this.titleTF);
            if (this.itemCount == 0)
            {
                this.statusTF.text = "This monster has no drops.";
                addChild(this.statusTF);
                this.scrollBar.visible = false;
                return;
            };
            var _local_4:Number = 0;
            var _local_5:int;
            while (_local_5 < _local_2.length)
            {
                _local_6 = this.buildRow(_local_2[_local_5], _local_5);
                _local_6.y = _local_4;
                this.content.addChild(_local_6);
                _local_4 = (_local_4 + _local_6.rowH);
                _local_5++;
            };
            this.contentHeight = _local_4;
            this.setupScroll();
        }

        private function resolveIcon(_arg_1:Object):String
        {
            var _local_2:* = "";
            var _local_3:String = ((_arg_1.sType != null) ? String(_arg_1.sType).toLowerCase() : "");
            if (_local_3 == "enhancement")
            {
                _local_2 = this.rootClass.getIconBySlot(_arg_1.sES);
            }
            else
            {
                if (((_local_3 == "serveruse") || (_local_3 == "clientuse")))
                {
                    if ((((("sFile" in _arg_1) && (!(_arg_1.sFile == null))) && (String(_arg_1.sFile).length > 0)) && (!(this.rootClass.world.getClass(_arg_1.sFile) == null))))
                    {
                        _local_2 = _arg_1.sFile;
                    }
                    else
                    {
                        _local_2 = _arg_1.sIcon;
                    };
                }
                else
                {
                    if ((((_arg_1.sIcon == null) || (_arg_1.sIcon == "")) || (_arg_1.sIcon == "none")))
                    {
                        if (((!(_arg_1.sLink == null)) && (!(String(_arg_1.sLink).toLowerCase() == "none"))))
                        {
                            _local_2 = "iidesign";
                        }
                        else
                        {
                            _local_2 = "iibag";
                        };
                    }
                    else
                    {
                        _local_2 = _arg_1.sIcon;
                    };
                };
            };
            return (_local_2);
        }

        private function buildRow(item:Object, index:int):DropRow
        {
            var iconHolder:Sprite;
            var iconClass:Class;
            var acClass:Class;
            var ac:DisplayObject;
            var ab:Rectangle;
            var arb:Rectangle;
            var b:Rectangle;
            var s:Number;
            var nb:Rectangle;
            var check:detailedCheck;
            var lb:Rectangle;
            var fb:Rectangle;
            var gb:Rectangle;
            var rateTF:TextField;
            var rDiv:Number;
            var eaSfx:String;
            var qtyTF:TextField;
            var questTF:TextField;
            var row:DropRow = new DropRow();
            row.itemData = item;
            row.mouseChildren = false;
            row.buttonMode = true;
            if (item.bCoins == 1)
            {
                try
                {
                    acClass = (getDefinitionByName("mcFadedAC") as Class);
                    ac = new (acClass)();
                    ac.alpha = 0.25;
                    ab = ac.getBounds(ac);
                    if (ab.height > 0)
                    {
                        ac.scaleX = (ac.scaleY = ((BASE_ROW_H - 4) / ab.height));
                    };
                    arb = ac.getBounds(row);
                    ac.x = (ac.x + ((VIEW_W - 52) - (arb.x + (arb.width / 2))));
                    ac.y = (ac.y + ((BASE_ROW_H / 2) - (arb.y + (arb.height / 2))));
                    row.addChild(ac);
                }
                catch(eAC:Error)
                {
                };
            };
            iconHolder = new Sprite();
            iconHolder.x = 4;
            iconHolder.y = ((BASE_ROW_H - ICON_SIZE) / 2);
            row.addChild(iconHolder);
            var sIcon:String = this.resolveIcon(item);
            var mcIcon:DisplayObject;
            try
            {
                iconClass = (this.rootClass.world.getClass(sIcon) as Class);
                mcIcon = iconHolder.addChild((new (iconClass)() as DisplayObject));
            }
            catch(e:Error)
            {
                try
                {
                    iconClass = (rootClass.world.getClass("iibag") as Class);
                    mcIcon = iconHolder.addChild((new (iconClass)() as DisplayObject));
                }
                catch(e2:Error)
                {
                    mcIcon = null;
                };
            };
            if (mcIcon != null)
            {
                b = mcIcon.getBounds(iconHolder);
                if (((b.width > 0) && (b.height > 0)))
                {
                    s = (ICON_SIZE / Math.max(b.width, b.height));
                    mcIcon.scaleX = (mcIcon.scaleY = s);
                    nb = mcIcon.getBounds(iconHolder);
                    mcIcon.x = (mcIcon.x - (nb.x + ((nb.width - ICON_SIZE) / 2)));
                    mcIcon.y = (mcIcon.y - (nb.y + ((nb.height - ICON_SIZE) / 2)));
                };
                if (this.isOwned(item.bHouse, item.ItemID))
                {
                    check = new detailedCheck();
                    iconHolder.addChild(check);
                    lb = check.getBounds(check);
                    if (lb.height > 0)
                    {
                        check.scaleX = (check.scaleY = (ICON_SIZE / lb.height));
                    };
                    fb = mcIcon.getBounds(iconHolder);
                    gb = check.getBounds(iconHolder);
                    check.x = (check.x + (((fb.x + (fb.width / 2)) - (gb.x + (gb.width / 2))) + CHECK_X_NUDGE));
                    check.y = (check.y + ((fb.y + (fb.height / 2)) - (gb.y + (gb.height / 2))));
                };
            };
            var nameX:int = 30;
            var colW:int = (((VIEW_W - nameX) - RATE_W) - 4);
            var nameTF:TextField = this.newTF(12, ((item.bUpg == 1) ? 16566089 : 0xFFFFFF), false, "left");
            nameTF.selectable = false;
            nameTF.mouseEnabled = false;
            nameTF.x = nameX;
            nameTF.y = 3;
            nameTF.width = colW;
            nameTF.height = 16;
            nameTF.text = ((item.sName != null) ? item.sName : "?");
            MailArt.cover(nameTF);
            row.addChild(nameTF);
            var showRate:Boolean = (!(item.iRate == null));
            if (showRate)
            {
                rateTF = this.newTF(12, 0xFFCC00, true, "right");
                rateTF.selectable = false;
                rateTF.mouseEnabled = false;
                rateTF.x = (VIEW_W - RATE_W);
                rateTF.y = 4;
                rateTF.width = RATE_W;
                rateTF.height = 16;
                rDiv = ((item.bVaryQty == true) ? int(item.iQty) : 1);
                eaSfx = ((rDiv > 1) ? " ea" : "");
                if (item.iRateBoosted != null)
                {
                    rateTF.htmlText = MailArt.embedHtml(((((("<font color='#FFCC00'>(" + this.formatRate(item.iRate, rDiv)) + " </font><font color='#66FF00'>+") + this.formatRate(item.iRateBoosted, rDiv)) + ")</font>") + eaSfx));
                }
                else
                {
                    rateTF.htmlText = MailArt.embedHtml(((("<font color='#FFCC00'>" + this.formatRate(item.iRate, rDiv)) + "</font>") + eaSfx));
                };
                row.addChild(rateTF);
            };
            var rarityTF:TextField = this.newTF(10, 10465992, false, "left");
            rarityTF.selectable = false;
            rarityTF.mouseEnabled = false;
            rarityTF.x = nameX;
            rarityTF.y = 16;
            rarityTF.width = colW;
            rarityTF.height = 14;
            rarityTF.text = this.rootClass.getRarityString(int(item.iRty));
            row.addChild(rarityTF);
            if (int(item.iStk) > 1)
            {
                qtyTF = this.newTF(((showRate) ? 10 : 12), 14729312, false, "right");
                qtyTF.selectable = false;
                qtyTF.mouseEnabled = false;
                qtyTF.x = (VIEW_W - RATE_W);
                qtyTF.y = ((showRate) ? 16 : 4);
                qtyTF.width = RATE_W;
                qtyTF.height = ((showRate) ? 14 : 16);
                qtyTF.text = this.formatQty(item);
                row.addChild(qtyTF);
            };
            var rowH:Number = BASE_ROW_H;
            var questHtml:String = this.buildInfoHtml(item);
            if (questHtml != null)
            {
                questTF = this.newTF(10, 0xFFFFFF, false, "left");
                questTF.selectable = false;
                questTF.mouseEnabled = false;
                questTF.multiline = true;
                questTF.wordWrap = true;
                questTF.width = (VIEW_W - 16);
                questTF.x = 8;
                questTF.y = BASE_ROW_H;
                questTF.autoSize = TextFieldAutoSize.LEFT;
                questTF.htmlText = MailArt.embedHtml(questHtml);
                MailArt.cover(questTF);
                row.addChild(questTF);
                rowH = ((BASE_ROW_H + questTF.height) + 4);
            };
            row.rowH = rowH;
            var hi:Shape = new Shape();
            row.baseAlpha = (((index % 2) == 0) ? 0 : 0.04);
            hi.graphics.beginFill(0xFFFFFF, row.baseAlpha);
            hi.graphics.drawRect(0, 0, VIEW_W, rowH);
            hi.graphics.endFill();
            row.addChildAt(hi, 0);
            row.hi = hi;
            row.addEventListener(MouseEvent.ROLL_OVER, this.onRowOver, false, 0, true);
            row.addEventListener(MouseEvent.ROLL_OUT, this.onRowOut, false, 0, true);
            row.addEventListener(MouseEvent.CLICK, this.onRowClick, false, 0, true);
            return (row);
        }

        private function buildInfoHtml(_arg_1:Object):String
        {
            var _local_2:Array = [];
            if (_arg_1.bEventDrop == true)
            {
                _local_2.push("<font color='#66FF00'>Event drop</font>");
            };
            var _local_3:Array = ((_arg_1.questGated is Array) ? _arg_1.questGated : null);
            if (((!(_local_3 == null)) && (_local_3.length > 0)))
            {
                _local_2.push((("<font color='#FFCC00'>Requires quest: " + _local_3.join(", ")) + "</font>"));
            }
            else
            {
                if (_arg_1.bQuestGated == true)
                {
                    _local_2.push("<font color='#FFCC00'>Requires a quest to obtain</font>");
                };
            };
            var _local_4:Array = ((_arg_1.questObjective is Array) ? _arg_1.questObjective : null);
            if (((!(_local_4 == null)) && (_local_4.length > 0)))
            {
                _local_2.push((("<font color='#66CCFF'>Quest objective: " + _local_4.join(", ")) + "</font>"));
            };
            if (_local_2.length == 0)
            {
                return (null);
            };
            return (_local_2.join("<br>"));
        }

        private function formatRate(_arg_1:*, _arg_2:Number=1):String
        {
            var _local_3:Number = Number(_arg_1);
            if (isNaN(_local_3))
            {
                return ("-");
            };
            _local_3 = (_local_3 / _arg_2);
            if (_local_3 > 100)
            {
                _local_3 = 100;
            };
            if (_local_3 == int(_local_3))
            {
                return (int(_local_3) + "%");
            };
            return (_local_3.toFixed(2) + "%");
        }

        private function formatQty(_arg_1:Object):String
        {
            var _local_2:int = int(_arg_1.iQty);
            if (_local_2 <= 1)
            {
                return ("x 1");
            };
            if (_arg_1.bVaryQty == true)
            {
                return ("x 1-" + _local_2);
            };
            return ("x " + _local_2);
        }

        private function setupScroll():void
        {
            this.content.y = 0;
            this.maxScroll = (this.contentHeight - VIEW_H);
            if (this.maxScroll <= 0)
            {
                this.maxScroll = 0;
                this.scrollBar.visible = false;
                return;
            };
            this.scrollBar.visible = true;
            var _local_1:Number = Math.max(MIN_THUMB, (VIEW_H * (VIEW_H / this.contentHeight)));
            if (_local_1 > VIEW_H)
            {
                _local_1 = VIEW_H;
            };
            this.thumb.height = _local_1;
            this.thumb.y = 0;
        }

        private function updateThumbFromContent():void
        {
            if (this.maxScroll <= 0)
            {
                return;
            };
            var _local_1:Number = (VIEW_H - this.thumb.height);
            if (_local_1 <= 0)
            {
                return;
            };
            var _local_2:Number = ((-(this.content.y) / this.maxScroll) * _local_1);
            if (_local_2 < 0)
            {
                _local_2 = 0;
            };
            if (_local_2 > _local_1)
            {
                _local_2 = _local_1;
            };
            this.thumb.y = _local_2;
        }

        private function onAddedToStage(_arg_1:Event):void
        {
            stage.addEventListener(MouseEvent.MOUSE_WHEEL, this.onWheel, false, 0, true);
        }

        private function onRemovedFromStage(_arg_1:Event):void
        {
            if (stage != null)
            {
                stage.removeEventListener(MouseEvent.MOUSE_WHEEL, this.onWheel);
            };
        }

        private function onWheel(_arg_1:MouseEvent):void
        {
            if (this.maxScroll <= 0)
            {
                return;
            };
            if (!this.hitTestPoint(_arg_1.stageX, _arg_1.stageY, true))
            {
                return;
            };
            this.content.y = (this.content.y + ((_arg_1.delta * WHEEL_STEP) / 3));
            if (this.content.y > 0)
            {
                this.content.y = 0;
            };
            if (this.content.y < -(this.maxScroll))
            {
                this.content.y = -(this.maxScroll);
            };
            this.updateThumbFromContent();
        }

        private function touchGet():Number
        {
            return (-(this.content.y));
        }

        private function touchSet(_arg_1:Number):void
        {
            this.content.y = -(_arg_1);
            this.updateThumbFromContent();
        }

        private function touchMax():Number
        {
            return (this.maxScroll);
        }

        private function onThumbDown(_arg_1:MouseEvent):void
        {
            if (this.maxScroll <= 0)
            {
                return;
            };
            this.dragging = true;
            this.dragStartMouseY = stage.mouseY;
            this.dragStartThumbY = this.thumb.y;
            stage.addEventListener(MouseEvent.MOUSE_MOVE, this.onStageMove, false, 0, true);
            stage.addEventListener(MouseEvent.MOUSE_UP, this.onStageUp, false, 0, true);
        }

        private function onTrackDown(_arg_1:MouseEvent):void
        {
            if (this.maxScroll <= 0)
            {
                return;
            };
            var _local_2:Number = (VIEW_H - this.thumb.height);
            if (_local_2 <= 0)
            {
                return;
            };
            var _local_3:Number = (this.track.mouseY - (this.thumb.height / 2));
            if (_local_3 < 0)
            {
                _local_3 = 0;
            };
            if (_local_3 > _local_2)
            {
                _local_3 = _local_2;
            };
            this.thumb.y = _local_3;
            this.content.y = (-(_local_3 / _local_2) * this.maxScroll);
            this.dragging = true;
            this.dragStartMouseY = stage.mouseY;
            this.dragStartThumbY = this.thumb.y;
            stage.addEventListener(MouseEvent.MOUSE_MOVE, this.onStageMove, false, 0, true);
            stage.addEventListener(MouseEvent.MOUSE_UP, this.onStageUp, false, 0, true);
        }

        private function onStageMove(_arg_1:MouseEvent):void
        {
            if (!this.dragging)
            {
                return;
            };
            var _local_2:Number = (VIEW_H - this.thumb.height);
            if (_local_2 <= 0)
            {
                return;
            };
            var _local_3:Number = (this.dragStartThumbY + (stage.mouseY - this.dragStartMouseY));
            if (_local_3 < 0)
            {
                _local_3 = 0;
            };
            if (_local_3 > _local_2)
            {
                _local_3 = _local_2;
            };
            this.thumb.y = _local_3;
            this.content.y = (-(_local_3 / _local_2) * this.maxScroll);
            _arg_1.updateAfterEvent();
        }

        private function onStageUp(_arg_1:MouseEvent):void
        {
            this.dragging = false;
            if (stage != null)
            {
                stage.removeEventListener(MouseEvent.MOUSE_MOVE, this.onStageMove);
                stage.removeEventListener(MouseEvent.MOUSE_UP, this.onStageUp);
            };
        }

        private function paintRow(_arg_1:DropRow, _arg_2:Number):void
        {
            _arg_1.hi.graphics.clear();
            _arg_1.hi.graphics.beginFill(0xFFFFFF, _arg_2);
            _arg_1.hi.graphics.drawRect(0, 0, VIEW_W, _arg_1.rowH);
            _arg_1.hi.graphics.endFill();
        }

        private function onRowOver(_arg_1:MouseEvent):void
        {
            var _local_2:DropRow = (_arg_1.currentTarget as DropRow);
            if (_local_2 == null)
            {
                return;
            };
            this.paintRow(_local_2, 0.14);
            var _local_3:* = this.rootClass.world.invTree[_local_2.itemData.ItemID];
            if (_local_3 == null)
            {
                _local_3 = _local_2.itemData;
            };
            var _local_4:String = this.rootClass.getItemInfoStringB(_local_3);
            _local_4 = _local_4.replace("<font size='12'><b>", "<font size='12' color='#FFFFFF'><b>");
            this.rootClass.ui.ToolTip.openWith({
                "str":_local_4,
                "invert":true
            });
        }

        private function onRowOut(_arg_1:MouseEvent):void
        {
            var _local_2:DropRow = (_arg_1.currentTarget as DropRow);
            if (_local_2 == null)
            {
                return;
            };
            this.paintRow(_local_2, ((_local_2 == this.selectedRow) ? 0.2 : _local_2.baseAlpha));
            this.rootClass.ui.ToolTip.close();
        }

        private function onRowClick(_arg_1:MouseEvent):void
        {
            var _local_2:DropRow = (_arg_1.currentTarget as DropRow);
            if (_local_2 == null)
            {
                return;
            };
            this.rootClass.mixer.playSound("Click");
            if (((!(this.selectedRow == null)) && (!(this.selectedRow == _local_2))))
            {
                this.paintRow(this.selectedRow, this.selectedRow.baseAlpha);
            };
            this.selectedRow = _local_2;
            this.paintRow(_local_2, 0.2);
            this.openPreview(_local_2.itemData);
        }

        private function isOwned(_arg_1:*, _arg_2:*):Boolean
        {
            var _local_3:*;
            for each (_local_3 in ((_arg_1) ? this.rootClass.world.myAvatar.houseitems : this.rootClass.world.myAvatar.items))
            {
                if (_local_3.ItemID == _arg_2)
                {
                    return (true);
                };
            };
            if (this.rootClass.world.bankinfo.isItemInBank(_arg_2))
            {
                return (true);
            };
            return (false);
        }

        private function openPreview(_arg_1:Object):void
        {
            this.previewItem = _arg_1;
            if (!this.expanded)
            {
                this.expanded = true;
                this.x = (this.x - (PREVIEW_W / 2));
                this.drawFrame(EXPANDED_W);
                this.buildPreviewPane();
                if (this.drag != null)
                {
                    this.drag.clamp();
                };
            };
            var _local_2:Boolean;
            if (String(_arg_1.sType).toLowerCase() != "enhancement")
            {
                switch (_arg_1.sES)
                {
                    case "Weapon":
                    case "he":
                    case "ba":
                    case "pe":
                    case "ar":
                    case "co":
                    case "mi":
                        _local_2 = (!((_arg_1.bUpg == 1) && (!(this.rootClass.world.myAvatar.isUpgraded()))));
                        break;
                    default:
                        _local_2 = false;
                };
            };
            this.layoutPreviewButtons(_local_2);
            this.previewHeaderTF.text = ((_arg_1.sName != null) ? _arg_1.sName : "?");
            MailArt.cover(this.previewHeaderTF);
            this.loadPreview(_arg_1);
        }

        private function buildPreviewPane():void
        {
            this.previewHeaderTF = this.newTF(13, 0xFFFFFF, true, "left");
            this.previewHeaderTF.selectable = false;
            this.previewHeaderTF.mouseEnabled = false;
            this.previewHeaderTF.x = (PANEL_W + 12);
            this.previewHeaderTF.y = 6;
            this.previewHeaderTF.width = (PREVIEW_W - 40);
            this.previewHeaderTF.height = 18;
            addChild(this.previewHeaderTF);
            this.prevCloseBtn = new Sprite();
            this.prevCloseBtn.graphics.beginFill(0, 0.5);
            this.prevCloseBtn.graphics.drawRect(0, 0, 18, 18);
            this.prevCloseBtn.graphics.endFill();
            this.prevCloseTF = this.newTF(14, 0xFFFFFF, true, "center");
            this.prevCloseTF.selectable = false;
            this.prevCloseTF.mouseEnabled = false;
            this.prevCloseTF.width = 18;
            this.prevCloseTF.height = 20;
            this.prevCloseTF.y = -1;
            this.prevCloseTF.text = "X";
            this.prevCloseBtn.addChild(this.prevCloseTF);
            this.prevCloseBtn.x = (EXPANDED_W - 24);
            this.prevCloseBtn.y = 5;
            this.prevCloseBtn.buttonMode = true;
            this.prevCloseBtn.mouseChildren = false;
            addChild(this.prevCloseBtn);
            this.prevCloseBtn.addEventListener(MouseEvent.CLICK, this.onPrevCloseClick, false, 0, true);
            this.prevCloseBtn.addEventListener(MouseEvent.ROLL_OVER, this.onPrevCloseOver, false, 0, true);
            this.prevCloseBtn.addEventListener(MouseEvent.ROLL_OUT, this.onPrevCloseOut, false, 0, true);
            this.previewHost = new MovieClip();
            this.previewHost.x = PV_X;
            this.previewHost.y = PV_Y;
            addChild(this.previewHost);
            this.previewMask = new Shape();
            this.previewMask.graphics.beginFill(0xFFFFFF, 1);
            this.previewMask.graphics.drawRect(0, 0, PV_W, PV_H);
            this.previewMask.graphics.endFill();
            this.previewMask.x = PV_X;
            this.previewMask.y = PV_Y;
            addChild(this.previewMask);
            this.previewHost.mask = this.previewMask;
            this.tryBtn = new Sprite();
            this.tryBtn.buttonMode = true;
            this.tryBtn.mouseChildren = false;
            this.tryTF = this.newTF(12, 0xFFFFFF, true, "center");
            this.tryTF.selectable = false;
            this.tryTF.mouseEnabled = false;
            this.tryTF.y = 4;
            this.tryTF.height = 18;
            this.tryTF.text = "Try Me";
            this.tryBtn.addChild(this.tryTF);
            addChild(this.tryBtn);
            this.tryBtn.addEventListener(MouseEvent.CLICK, this.onTryClick, false, 0, true);
            this.tryBtn.addEventListener(MouseEvent.ROLL_OVER, this.onTryOver, false, 0, true);
            this.tryBtn.addEventListener(MouseEvent.ROLL_OUT, this.onTryOut, false, 0, true);
            this.wikiBtn = new Sprite();
            this.wikiBtn.buttonMode = true;
            this.wikiBtn.mouseChildren = false;
            this.wikiTF = this.newTF(12, 0xFFFFFF, true, "center");
            this.wikiTF.selectable = false;
            this.wikiTF.mouseEnabled = false;
            this.wikiTF.y = 4;
            this.wikiTF.height = 18;
            this.wikiTF.text = "Wiki";
            this.wikiBtn.addChild(this.wikiTF);
            addChild(this.wikiBtn);
            this.wikiBtn.addEventListener(MouseEvent.CLICK, this.onWikiClick, false, 0, true);
            this.wikiBtn.addEventListener(MouseEvent.ROLL_OVER, this.onWikiOver, false, 0, true);
            this.wikiBtn.addEventListener(MouseEvent.ROLL_OUT, this.onWikiOut, false, 0, true);
            this.assetLoader = new PreviewAssetLoader(this.previewHost, this.rootClass, false);
        }

        private function drawBtnBg(_arg_1:Sprite, _arg_2:Number, _arg_3:Boolean):void
        {
            _arg_1.graphics.clear();
            _arg_1.graphics.lineStyle(1, 0x555555, 1);
            _arg_1.graphics.beginFill(((_arg_3) ? 0x2E2E2E : 0x1A1A1A), 1);
            _arg_1.graphics.drawRect(0, 0, _arg_2, BTN_H);
            _arg_1.graphics.endFill();
        }

        private function layoutPreviewButtons(_arg_1:Boolean):void
        {
            this.tryBtn.visible = _arg_1;
            if (_arg_1)
            {
                this.tryW = ((PV_W - 8) / 2);
                this.wikiW = this.tryW;
                this.drawBtnBg(this.tryBtn, this.tryW, false);
                this.tryBtn.x = PV_X;
                this.tryBtn.y = BTN_Y;
                this.tryTF.width = this.tryW;
                this.drawBtnBg(this.wikiBtn, this.wikiW, false);
                this.wikiBtn.x = ((PV_X + this.tryW) + 8);
                this.wikiBtn.y = BTN_Y;
                this.wikiTF.width = this.wikiW;
            }
            else
            {
                this.wikiW = PV_W;
                this.drawBtnBg(this.wikiBtn, this.wikiW, false);
                this.wikiBtn.x = PV_X;
                this.wikiBtn.y = BTN_Y;
                this.wikiTF.width = this.wikiW;
            };
        }

        private function clearPreview():void
        {
            if (this.assetLoader != null)
            {
                this.assetLoader.clearPreview();
            };
        }

        private function loadPreview(_arg_1:Object):void
        {
            if (this.assetLoader == null)
            {
                return;
            };
            if (String(_arg_1.sType).toLowerCase() != "enhancement")
            {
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
                        if (((String(_arg_1.sType).toLowerCase() == "item") && (!(String(_arg_1.sLink).toLowerCase() == "none"))))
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
                                if (((String(_arg_1.sType).toLowerCase() == "serveruse") || (String(_arg_1.sType).toLowerCase() == "clientuse")))
                                {
                                    this.loadBag(_arg_1);
                                }
                                else
                                {
                                    this.loadBag(_arg_1, true);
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

        private function loadEnhancement(_arg_1:Object):void
        {
            var _local_2:Class;
            var _local_3:MovieClip;
            this.clearPreview();
            try
            {
                _local_2 = (this.rootClass.world.getClass("iidesign") as Class);
                _local_3 = new (_local_2)();
                _local_3.scaleX = (_local_3.scaleY = 3);
                this.previewHost.addChild(_local_3);
                this.addGlow(_local_3);
            }
            catch(err:Error)
            {
            };
        }

        private function loadBag(_arg_1:Object, _arg_2:Boolean=false):void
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
                this.previewHost.addChild(_local_3);
                this.addGlow(_local_3);
            }
            catch(e:Error)
            {
            };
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

        private function loadMisc(_arg_1:String, _arg_2:String):void
        {
            this.clearPreview();
            this.sLinkMisc = _arg_2;
            this.assetLoader.loadAsset((Game.serverFilePath + _arg_1), _arg_2, "misc", this.onLoadMiscComplete, this.onLoadError);
        }

        private function loadArmor(_arg_1:String, _arg_2:String):void
        {
            this.clearPreview();
            this.sLinkArmor = _arg_2;
            this.assetLoader.loadAsset(((((Game.serverFilePath + "classes/") + this.rootClass.world.myAvatar.objData.strGender) + "/") + _arg_1), _arg_2, "armor", this.onLoadArmorComplete, this.onLoadError);
        }

        private function onLoadArmorComplete(_arg_1:Event, _arg_2:String, _arg_3:String):void
        {
            var _local_4:* = this.previewHost.addChild(new AvatarMC());
            _local_4.visible = false;
            _local_4.strGender = this.rootClass.world.myAvatar.objData.strGender;
            var _local_5:* = new Avatar(this.rootClass);
            _local_5.isCharPage = true;
            _local_5.objData = this.rootClass.copyObj(this.rootClass.world.myAvatar.objData);
            _local_4.pAV = _local_5;
            _local_4.pAV.pMC = _local_4;
            _local_4.world = MovieClip(Game.root).world;
            _local_4.hideHPBar();
            _local_4.name = "previewMC";
            _local_4.x = (PV_W / 2);
            _local_4.y = (PV_H - 28);
            _local_4.scaleX = (_local_4.scaleY = 1.65);
            this.addGlow(_local_4.mcChar, false);
            _local_4.loadArmorPiecesFromDomain(this.sLinkArmor, this.assetLoader.applicationDomain);
            _local_4.visible = true;
        }

        private function loadHouse(_arg_1:String):void
        {
            this.clearPreview();
            var _local_2:String = _arg_1.substring(0, (_arg_1.length - 4));
            this.assetLoader.loadAsset((((Game.serverFilePath + "maps/") + _local_2) + "_preview.swf"), _arg_1, "house", this.onLoadHouseComplete, this.onLoadError);
        }

        private function loadHouseItem(_arg_1:String, _arg_2:String):void
        {
            this.clearPreview();
            this.assetLoader.loadAsset((Game.serverFilePath + _arg_1), _arg_2, "houseitem", this.onLoadHouseItemComplete, this.onLoadError);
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
            if (mc == null)
            {
                return;
            };
            mc.scaleX = (mc.scaleY = 0.3);
            this.previewHost.addChild(mc);
            this.addGlow(mc);
        }

        private function onLoadCapeComplete(_arg_1:Event, _arg_2:String, _arg_3:String):void
        {
            var _local_4:Class;
            var _local_5:MovieClip;
            try
            {
                _local_4 = this.assetLoader.getDefinition(this.sLinkCape);
                _local_5 = new (_local_4)();
                _local_5.scaleX = (_local_5.scaleY = 0.5);
                this.previewHost.addChild(_local_5);
                this.addGlow(_local_5);
            }
            catch(e:Error)
            {
            };
        }

        private function onLoadHelmComplete(_arg_1:Event, _arg_2:String, _arg_3:String):void
        {
            var _local_4:Class;
            var _local_5:MovieClip;
            var _local_6:Class;
            var _local_7:MovieClip;
            try
            {
                _local_4 = this.assetLoader.getDefinition(this.sLinkHelm);
                _local_5 = new (_local_4)();
                _local_5.scaleX = (_local_5.scaleY = 0.8);
                this.previewHost.addChild(_local_5);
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

        private function onLoadPetComplete(_arg_1:Event, _arg_2:String, _arg_3:String):void
        {
            var _local_5:MovieClip;
            var _local_4:Class = this.assetLoader.getDefinition(this.sLinkPet);
            if (_local_4 != null)
            {
                _local_5 = new (_local_4)();
                _local_5.scaleX = (_local_5.scaleY = 2);
                this.previewHost.addChild(_local_5);
                this.addGlow(_local_5);
            };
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
            if (mc == null)
            {
                return;
            };
            this.previewHost.addChild(mc);
            this.addGlow(mc);
        }

        private function onLoadHouseComplete(_arg_1:Event, _arg_2:String, _arg_3:String):void
        {
            var _local_9:MovieClip;
            var _local_4:String = _arg_2;
            var _local_5:String = _local_4.substring(0, (_local_4.length - 4));
            var _local_6:int = (_local_4.lastIndexOf("/") + 1);
            var _local_7:* = (_local_5.substr(_local_6).split("-").join("_") + "_preview");
            var _local_8:Class = this.assetLoader.getDefinition(_local_7);
            if (_local_8 != null)
            {
                _local_9 = new (_local_8)();
                this.previewHost.addChild(_local_9);
                this.addGlow(_local_9);
            };
        }

        private function onLoadHouseItemComplete(_arg_1:Event, _arg_2:String, _arg_3:String):void
        {
            var _local_5:MovieClip;
            var _local_4:Class = this.assetLoader.getDefinition(_arg_2);
            if (_local_4 != null)
            {
                _local_5 = new (_local_4)();
                this.previewHost.addChild(_local_5);
                this.addGlow(_local_5);
            };
        }

        private function onLoadError(_arg_1:String):void
        {
        }

        private function addGlow(_arg_1:MovieClip, _arg_2:Boolean=true):void
        {
            _arg_1.filters = [WHITE_GLOW];
            _arg_1.mouseEnabled = (_arg_1.mouseChildren = false);
            if (_arg_2)
            {
                this.repositionPreview(_arg_1);
            };
        }

        private function repositionPreview(_arg_1:MovieClip):void
        {
            var _local_2:Rectangle = _arg_1.getBounds(this.previewHost);
            var _local_3:Number = 1;
            if (_local_2.height > PV_H)
            {
                _local_3 = Math.min(_local_3, (PV_H / _local_2.height));
            };
            if (_local_2.width > PV_W)
            {
                _local_3 = Math.min(_local_3, (PV_W / _local_2.width));
            };
            if (_local_3 < 1)
            {
                _arg_1.scaleX = (_arg_1.scaleX * _local_3);
                _arg_1.scaleY = (_arg_1.scaleY * _local_3);
                _local_2 = _arg_1.getBounds(this.previewHost);
            };
            _arg_1.x = (_arg_1.x - ((_local_2.x + (_local_2.width / 2)) - (PV_W / 2)));
            _arg_1.y = (_arg_1.y - ((_local_2.y + (_local_2.height / 2)) - (PV_H / 2)));
        }

        private function onTryClick(_arg_1:MouseEvent):void
        {
            if (this.previewItem == null)
            {
                return;
            };
            this.rootClass.mixer.playSound("Click");
            this.rootClass.xTryMe(this.previewItem);
        }

        private function onWikiClick(_arg_1:MouseEvent):void
        {
            if (this.previewItem == null)
            {
                return;
            };
            navigateToURL(new URLRequest(("http://aqwwiki.wikidot.com/" + this.previewItem.sName)), "_blank");
        }

        private function onTryOver(_arg_1:MouseEvent):void
        {
            this.drawBtnBg(this.tryBtn, this.tryW, true);
            this.rootClass.ui.ToolTip.openWith({"str":"Try Me!"});
        }

        private function onTryOut(_arg_1:MouseEvent):void
        {
            this.drawBtnBg(this.tryBtn, this.tryW, false);
            this.rootClass.ui.ToolTip.close();
        }

        private function onWikiOver(_arg_1:MouseEvent):void
        {
            this.drawBtnBg(this.wikiBtn, this.wikiW, true);
            this.rootClass.ui.ToolTip.openWith({"str":"Search on Wiki"});
        }

        private function onWikiOut(_arg_1:MouseEvent):void
        {
            this.drawBtnBg(this.wikiBtn, this.wikiW, false);
            this.rootClass.ui.ToolTip.close();
        }

        private function onPrevCloseClick(_arg_1:MouseEvent):void
        {
            this.collapsePreview();
        }

        private function onPrevCloseOver(_arg_1:MouseEvent):void
        {
            this.prevCloseTF.textColor = 16733525;
        }

        private function onPrevCloseOut(_arg_1:MouseEvent):void
        {
            this.prevCloseTF.textColor = 0xFFFFFF;
        }

        private function teardownPreview():void
        {
            if (this.assetLoader != null)
            {
                this.assetLoader.dispose();
                this.assetLoader = null;
            };
            if (this.prevCloseBtn != null)
            {
                this.prevCloseBtn.removeEventListener(MouseEvent.CLICK, this.onPrevCloseClick);
                this.prevCloseBtn.removeEventListener(MouseEvent.ROLL_OVER, this.onPrevCloseOver);
                this.prevCloseBtn.removeEventListener(MouseEvent.ROLL_OUT, this.onPrevCloseOut);
            };
            if (this.tryBtn != null)
            {
                this.tryBtn.removeEventListener(MouseEvent.CLICK, this.onTryClick);
                this.tryBtn.removeEventListener(MouseEvent.ROLL_OVER, this.onTryOver);
                this.tryBtn.removeEventListener(MouseEvent.ROLL_OUT, this.onTryOut);
            };
            if (this.wikiBtn != null)
            {
                this.wikiBtn.removeEventListener(MouseEvent.CLICK, this.onWikiClick);
                this.wikiBtn.removeEventListener(MouseEvent.ROLL_OVER, this.onWikiOver);
                this.wikiBtn.removeEventListener(MouseEvent.ROLL_OUT, this.onWikiOut);
            };
            this.removeIf(this.previewHeaderTF);
            this.removeIf(this.prevCloseBtn);
            this.removeIf(this.previewHost);
            this.removeIf(this.previewMask);
            this.removeIf(this.tryBtn);
            this.removeIf(this.wikiBtn);
            this.previewHeaderTF = null;
            this.prevCloseBtn = null;
            this.previewHost = null;
            this.previewMask = null;
            this.tryBtn = null;
            this.wikiBtn = null;
            this.previewItem = null;
        }

        private function removeIf(_arg_1:DisplayObject):void
        {
            if (((!(_arg_1 == null)) && (_arg_1.parent == this)))
            {
                removeChild(_arg_1);
            };
        }

        private function collapsePreview():void
        {
            if (!this.expanded)
            {
                return;
            };
            this.teardownPreview();
            this.expanded = false;
            this.x = (this.x + (PREVIEW_W / 2));
            this.drawFrame(PANEL_W);
            if (this.drag != null)
            {
                this.drag.clamp();
            };
            if (this.selectedRow != null)
            {
                this.paintRow(this.selectedRow, this.selectedRow.baseAlpha);
                this.selectedRow = null;
            };
        }

        private function onCloseClick(_arg_1:MouseEvent):void
        {
            this.fClose();
        }

        private function onCloseOver(_arg_1:MouseEvent):void
        {
            this.closeTF.textColor = 16733525;
        }

        private function onCloseOut(_arg_1:MouseEvent):void
        {
            this.closeTF.textColor = 0xFFFFFF;
        }

        private function frameBounds(_arg_1:DisplayObject):Rectangle
        {
            var _local_2:Point = _arg_1.globalToLocal(localToGlobal(new Point(0, 0)));
            var _local_3:Point = _arg_1.globalToLocal(localToGlobal(new Point(((this.expanded) ? EXPANDED_W : PANEL_W), PANEL_H)));
            return (new Rectangle(_local_2.x, _local_2.y, (_local_3.x - _local_2.x), (_local_3.y - _local_2.y)));
        }

        public function resetPosition():void
        {
            if (this.drag != null)
            {
                this.drag.reset(((960 - ((this.expanded) ? EXPANDED_W : PANEL_W)) / 2), ((550 - PANEL_H) / 2));
            };
        }

        public function fClose():void
        {
            if (this.touch != null)
            {
                this.touch.detach();
                this.touch = null;
            };
            if (this.drag != null)
            {
                this.drag.detach();
                this.drag = null;
            };
            if (this.expanded)
            {
                this.teardownPreview();
            };
            removeEventListener(Event.ADDED_TO_STAGE, this.onAddedToStage);
            removeEventListener(Event.REMOVED_FROM_STAGE, this.onRemovedFromStage);
            if (stage != null)
            {
                stage.removeEventListener(MouseEvent.MOUSE_WHEEL, this.onWheel);
            };
            if (this.thumb != null)
            {
                this.thumb.removeEventListener(MouseEvent.MOUSE_DOWN, this.onThumbDown);
            };
            if (this.track != null)
            {
                this.track.removeEventListener(MouseEvent.MOUSE_DOWN, this.onTrackDown);
            };
            if (this.closeBtn != null)
            {
                this.closeBtn.removeEventListener(MouseEvent.CLICK, this.onCloseClick);
                this.closeBtn.removeEventListener(MouseEvent.ROLL_OVER, this.onCloseOver);
                this.closeBtn.removeEventListener(MouseEvent.ROLL_OUT, this.onCloseOut);
            };
            if (stage != null)
            {
                stage.removeEventListener(MouseEvent.MOUSE_MOVE, this.onStageMove);
                stage.removeEventListener(MouseEvent.MOUSE_UP, this.onStageUp);
            };
            if ((((!(this.rootClass == null)) && (!(this.rootClass.ui == null))) && (!(this.rootClass.ui.ToolTip == null))))
            {
                this.rootClass.ui.ToolTip.close();
            };
            if (parent != null)
            {
                parent.removeChild(this);
            };
        }


    }
}//package liteAssets.draw

import flash.display.Sprite;
import flash.display.Shape;

class DropRow extends Sprite 
{

    public var itemData:Object;
    public var hi:Shape;
    public var baseAlpha:Number = 0;
    public var rowH:Number = 30;


}


