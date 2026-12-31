// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.draw.MailWindow

package liteAssets.draw
{
    import flash.display.Sprite;
    import flash.display.MovieClip;
    import flash.display.Shape;
    import flash.text.TextField;
    import flash.text.TextFormat;
    import flash.geom.Rectangle;
    import flash.utils.Dictionary;
    import liteAssets.mobile.TouchScroll;
    import flash.display.Stage;
    import flash.display.Graphics;
    import flash.events.MouseEvent;
    import flash.geom.Matrix;
    import flash.events.Event;
    import flash.display.DisplayObject;
    import flash.geom.Point;
    import flash.display.Loader;
    import flash.events.TextEvent;
    import flash.display.LoaderInfo;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import flash.system.*;
    import liteAssets.mobile.*;
    import flash.text.*;
    import flash.net.*;
    import flash.utils.*;

    public class MailWindow extends Sprite 
    {

        private static const W:int = 660;
        private static const H:int = 430;
        private static const ROW_H:int = 58;
        private static const LIST_X:int = 16;
        private static const LIST_Y:int = 72;
        private static const LIST_W:int = 222;
        private static const LIST_H:int = 340;
        private static const BODY_X:int = 264;
        private static const BODY_W:int = 368;
        private static const CARD_X0:int = 14;

        private var hub:MailHub;
        private var rootClass:MovieClip;
        private var bg:MovieClip;
        private var fallbackBg:Shape;
        private var fallbackTitle:TextField;
        private var fallbackClose:Sprite;
        private var fmtHeaderGold:TextFormat;
        private var fmtHeaderCount:TextFormat;
        private var fmtFromLabel:TextFormat;
        private var fmtFromName:TextFormat;
        private var fmtTrayLabelGold:TextFormat;
        private var fmtTrayLabelCount:TextFormat;
        private var tfListHeader:TextField;
        private var tfListUnread:TextField;
        private var listViewport:Sprite;
        private var listRect:Rectangle = new Rectangle();
        private var listHolder:Sprite;
        private var rows:Array = [];
        private var rowsFirst:int = -1;
        private var listRowW:int = 0;
        private var listScrollY:int = 0;
        private var sbTrack:Sprite;
        private var sbThumb:Sprite;
        private var listThumbH:int = 0;
        private var emptyEnvelope:Shape;
        private var emptyLabel:TextField;
        private var parchment:Shape;
        private var tfSubject:TextField;
        private var tfMetaFrom:TextField;
        private var tfMetaDate:TextField;
        private var tfExpiry:TextField;
        private var divider:Shape;
        private var emptyLetterLabel:TextField;
        private var bodyViewport:Sprite;
        private var bodyHolder:Sprite;
        private var bodyScrollY:Number = 0;
        private var bodyContentH:Number = 0;
        private var bodyVpH:Number = 0;
        private var bodySbTrack:Sprite;
        private var bodySbThumb:Sprite;
        private var bodyThumbH:int = 0;
        private var loaders:Array = [];
        private var imgMeta:Dictionary = new Dictionary();
        private var tray:Sprite;
        private var trayClaimBtn:Sprite;
        private var tfTrayLabel:TextField;
        private var tfTrayStatus:TextField;
        private var cards:Array = [];
        private var cardView:Sprite;
        private var cardHolder:Sprite;
        private var cardSbTrack:Sprite;
        private var cardSbThumb:Sprite;
        private var cardScrollY:Number = 0;
        private var cardViewH:Number = 0;
        private var cardContentH:Number = 0;
        private var cardThumbH:int = 0;
        private var listTouch:TouchScroll;
        private var bodyTouch:TouchScroll;
        private var cardTouch:TouchScroll;
        private var trayM:Object;
        private var trayMailId:* = null;
        private var trayClaimed:Boolean = false;
        private var paneM:Object;
        private var blockedTip:Boolean = false;
        private var selectedId:* = null;
        private var wheelStage:Stage;
        private var dragStage:Stage;
        private var dragMode:String = "";
        private var dragOff:Number = 0;
        private var cardAnimRunning:Boolean = false;
        private var animDeadline:int = 0;
        private var destroyed:Boolean = false;

        public function MailWindow(_arg_1:MailHub)
        {
            this.hub = _arg_1;
            this.rootClass = _arg_1.rootClass;
            x = 150;
            y = 45;
            this.buildFormats();
            this.buildChrome();
            this.buildListPanel();
            this.buildLetterPane();
            this.listTouch = TouchScroll.attach(this.listViewport, this.getListPos, this.setListPos, this.getListMax);
            this.bodyTouch = TouchScroll.attach(this.bodyViewport, this.getBodyPos, this.setBodyPos, this.getBodyMax);
            if (stage != null)
            {
                this.hookWheel();
            }
            else
            {
                addEventListener(Event.ADDED_TO_STAGE, this.onAddedToStage, false, 0, true);
            };
        }

        private static function setRuns(_arg_1:TextField, _arg_2:String, _arg_3:TextFormat, _arg_4:String, _arg_5:TextFormat):void
        {
            _arg_1.text = (_arg_2 + _arg_4);
            if (_arg_2.length > 0)
            {
                _arg_1.setTextFormat(_arg_3, 0, _arg_2.length);
            };
            if (_arg_4.length > 0)
            {
                _arg_1.setTextFormat(_arg_5, _arg_2.length, (_arg_2.length + _arg_4.length));
            };
        }

        private static function clampLines(_arg_1:TextField, _arg_2:String, _arg_3:int):void
        {
            var _local_7:int;
            _arg_1.text = _arg_2;
            if (_arg_1.numLines <= _arg_3)
            {
                _arg_1.height = (_arg_1.textHeight + 4);
                return;
            };
            var _local_4:int;
            var _local_5:int = (_arg_2.length - 1);
            var _local_6:int;
            while (_local_4 <= _local_5)
            {
                _local_7 = ((_local_4 + _local_5) >> 1);
                _arg_1.text = (_arg_2.substr(0, _local_7) + "…");
                if (_arg_1.numLines <= _arg_3)
                {
                    _local_6 = _local_7;
                    _local_4 = (_local_7 + 1);
                }
                else
                {
                    _local_5 = (_local_7 - 1);
                };
            };
            _arg_1.text = (_arg_2.substr(0, _local_6) + "…");
            _arg_1.height = (_arg_1.textHeight + 4);
        }


        public function refresh():void
        {
            if (this.destroyed)
            {
                return;
            };
            var _local_1:Object = this.ensureSelection();
            this.rebuildRows();
            this.updateListHeader();
            if (((!(_local_1 == null)) && (_local_1 === this.paneM)))
            {
                this.refreshTray(_local_1);
            }
            else
            {
                this.rebuildLetterPane(_local_1);
            };
            this.updateCardAnimState();
        }

        private function refreshTray(_arg_1:Object):void
        {
            if (((this.tray == null) && ((_arg_1.att == null) || (_arg_1.att.length == 0))))
            {
                return;
            };
            if (((((!(this.tray == null)) && (this.trayMailId == _arg_1.id)) && (this.trayClaimed == this.hub.isClaimed(_arg_1))) && (this.cards.length == _arg_1.att.length)))
            {
                this.updateTrayState(_arg_1);
                return;
            };
            this.clearTray();
            this.buildTrayIfAny(_arg_1);
            this.bodyVpH = Math.max(0, ((this.trayTopFor(_arg_1) - 8) - this.bodyViewport.y));
            this.layoutBodyScrollbar();
        }

        public function refreshRows():void
        {
            if (this.destroyed)
            {
                return;
            };
            this.renderRows(true);
        }

        public function claimDone(_arg_1:Object, _arg_2:Array):void
        {
            var _local_3:int;
            var _local_4:int;
            if (((((this.destroyed) || (this.paneM == null)) || (_arg_1 == null)) || (!(this.paneM.id == _arg_1.id))))
            {
                return;
            };
            this.clearTray();
            this.buildTrayIfAny(_arg_1);
            this.bodyVpH = Math.max(0, ((this.trayTopFor(_arg_1) - 8) - this.bodyViewport.y));
            this.layoutBodyScrollbar();
            if (((!(_arg_2 == null)) && (_arg_2.length > 0)))
            {
                _local_3 = 0;
                while (_local_3 < _arg_2.length)
                {
                    _local_4 = int(_arg_2[_local_3]);
                    if ((((_local_4 >= 0) && (_local_4 < this.cards.length)) && (!(this.cards[_local_4] == null))))
                    {
                        MailCard(this.cards[_local_4]).pop((_local_3 * 90));
                    };
                    _local_3++;
                };
                this.animDeadline = (((getTimer() + (_arg_2.length * 90)) + 260) + 60);
            };
            this.updateCardAnimState();
        }

        public function bodyLoaded(_arg_1:Object):void
        {
            if (((((this.destroyed) || (this.paneM == null)) || (_arg_1 == null)) || (!(this.paneM.id == _arg_1.id))))
            {
                return;
            };
            this.clearBodyContent();
            this.buildBodyContent(_arg_1);
        }

        public function destroy():void
        {
            var _local_1:int;
            var _local_2:MailRow;
            if (this.destroyed)
            {
                return;
            };
            this.destroyed = true;
            this.unhookWheel();
            removeEventListener(Event.ADDED_TO_STAGE, this.onAddedToStage);
            this.removeDragListeners();
            if (this.cardAnimRunning)
            {
                removeEventListener(Event.ENTER_FRAME, this.onCardTick);
                this.cardAnimRunning = false;
            };
            if (this.listTouch != null)
            {
                this.listTouch.detach();
            };
            if (this.bodyTouch != null)
            {
                this.bodyTouch.detach();
            };
            this.listTouch = null;
            this.bodyTouch = null;
            this.clearBodyContent();
            this.clearTray();
            _local_1 = 0;
            while (_local_1 < this.rows.length)
            {
                _local_2 = this.rows[_local_1];
                _local_2.removeEventListener(MouseEvent.CLICK, this.onRowClick);
                _local_2.removeEventListener(MouseEvent.ROLL_OVER, this.onRowOver);
                _local_2.removeEventListener(MouseEvent.ROLL_OUT, this.onRowOut);
                _local_2.destroy();
                _local_1++;
            };
            this.rows = [];
            try
            {
                this.sbTrack.removeEventListener(MouseEvent.MOUSE_DOWN, this.onListTrackDown);
            }
            catch(e:Error)
            {
            };
            try
            {
                this.bodySbTrack.removeEventListener(MouseEvent.MOUSE_DOWN, this.onBodyTrackDown);
            }
            catch(e2:Error)
            {
            };
            try
            {
                if (((!(this.bg == null)) && (!(this.bg.btnClose == null))))
                {
                    this.bg.btnClose.removeEventListener(MouseEvent.CLICK, this.onCloseClick);
                };
            }
            catch(e3:Error)
            {
            };
            if (this.fallbackClose != null)
            {
                this.fallbackClose.removeEventListener(MouseEvent.CLICK, this.onCloseClick);
            };
            try
            {
                this.rootClass.ui.ToolTip.close();
            }
            catch(e4:Error)
            {
            };
            while (numChildren > 0)
            {
                removeChildAt(0);
            };
        }

        private function buildFormats():void
        {
            this.fmtHeaderGold = MailArt.fmt(12, MailArt.GOLD, true);
            this.fmtHeaderCount = MailArt.fmt(12, 0x999999);
            this.fmtFromLabel = MailArt.fmt(11, 7032366, true);
            this.fmtFromName = MailArt.fmt(11, 7032366);
            this.fmtTrayLabelGold = MailArt.fmt(11, MailArt.GOLD, true);
            this.fmtTrayLabelCount = MailArt.fmt(11, 0xBBBBBB);
        }

        private function buildChrome():void
        {
            var cls:Class;
            try
            {
                cls = (getDefinitionByName("LPFPanelBg") as Class);
            }
            catch(e:Error)
            {
                cls = null;
            };
            if (cls != null)
            {
                try
                {
                    this.bg = (new (cls)() as MovieClip);
                }
                catch(e2:Error)
                {
                    bg = null;
                };
            };
            if (this.bg != null)
            {
                addChildAt(this.bg, 0);
                try
                {
                    this.bg.frame.width = W;
                    this.bg.frame.height = H;
                    this.bg.bg.width = (W - 12);
                    this.bg.bg.height = (H - 10);
                    this.bg.btnClose.x = (W - 31);
                }
                catch(e3:Error)
                {
                };
                try
                {
                    if (("dragonLeft" in this.bg))
                    {
                        this.bg.dragonLeft.visible = false;
                    };
                }
                catch(e4:Error)
                {
                };
                try
                {
                    if (("dragonRight" in this.bg))
                    {
                        this.bg.dragonRight.visible = false;
                    };
                }
                catch(e5:Error)
                {
                };
                try
                {
                    this.bg.tTitle.text = "Mailbox";
                    this.bg.tTitle.textColor = 0xFFFFFF;
                    this.bg.tTitle.x = int((330 - (this.bg.tTitle.width / 2)));
                }
                catch(e6:Error)
                {
                };
                try
                {
                    this.bg.btnClose.addEventListener(MouseEvent.CLICK, this.onCloseClick, false, 0, true);
                }
                catch(e7:Error)
                {
                };
            }
            else
            {
                this.buildFallbackChrome();
            };
        }

        private function buildFallbackChrome():void
        {
            this.fallbackBg = new Shape();
            var _local_1:Graphics = this.fallbackBg.graphics;
            _local_1.beginFill(0x1A1A1A);
            _local_1.lineStyle(2, MailArt.TRIM, 1, true);
            _local_1.drawRoundRect(0, 0, W, H, 12, 12);
            _local_1.endFill();
            addChildAt(this.fallbackBg, 0);
            this.fallbackTitle = MailArt.tf(14, 0xFFFFFF, true);
            this.fallbackTitle.text = "Mailbox";
            this.fallbackTitle.x = int((330 - (this.fallbackTitle.width / 2)));
            this.fallbackTitle.y = 10;
            addChild(this.fallbackTitle);
            this.fallbackClose = new Sprite();
            var _local_2:Graphics = this.fallbackClose.graphics;
            _local_2.beginFill(3807770);
            _local_2.lineStyle(1, 9054762, 1, true);
            _local_2.drawRoundRect(0, 0, 22, 22, 6, 6);
            _local_2.endFill();
            var _local_3:TextField = MailArt.tf(12, 16748688, true);
            _local_3.text = "X";
            _local_3.x = Math.round(((22 - _local_3.width) / 2));
            _local_3.y = Math.round(((22 - _local_3.height) / 2));
            this.fallbackClose.addChild(_local_3);
            this.fallbackClose.x = (W - 31);
            this.fallbackClose.y = 8;
            this.fallbackClose.buttonMode = true;
            this.fallbackClose.mouseChildren = false;
            this.fallbackClose.addEventListener(MouseEvent.CLICK, this.onCloseClick, false, 0, true);
            addChild(this.fallbackClose);
        }

        private function onCloseClick(_arg_1:MouseEvent):void
        {
            try
            {
                this.hub.closeWindow();
            }
            catch(err:Error)
            {
            };
        }

        private function buildListPanel():void
        {
            var _local_1:Shape = new Shape();
            var _local_2:Graphics = _local_1.graphics;
            _local_2.beginFill(657930);
            _local_2.lineStyle(1, 0x2A2A2A, 1, true);
            _local_2.drawRoundRect(14, 44, 226, 372, 12, 12);
            _local_2.endFill();
            addChild(_local_1);
            this.tfListHeader = MailArt.tf(12, MailArt.GOLD, true);
            this.tfListHeader.x = 24;
            this.tfListHeader.y = 50;
            addChild(this.tfListHeader);
            this.tfListUnread = MailArt.tf(11, 0xBBBBBB);
            this.tfListUnread.y = 52;
            addChild(this.tfListUnread);
            this.listViewport = new Sprite();
            this.listViewport.x = LIST_X;
            this.listViewport.y = LIST_Y;
            addChild(this.listViewport);
            this.listHolder = new Sprite();
            this.listViewport.addChild(this.listHolder);
            this.sbTrack = new Sprite();
            this.sbThumb = new Sprite();
            this.sbTrack.addChild(this.sbThumb);
            addChild(this.sbTrack);
            this.sbTrack.addEventListener(MouseEvent.MOUSE_DOWN, this.onListTrackDown, false, 0, true);
            this.emptyEnvelope = new Shape();
            addChild(this.emptyEnvelope);
            this.emptyLabel = MailArt.tf(12, 0x999999);
            this.emptyLabel.text = "No letters yet";
            addChild(this.emptyLabel);
        }

        private function buildLetterPane():void
        {
            this.parchment = new Shape();
            addChild(this.parchment);
            this.drawParchment();
            this.tfSubject = MailArt.tf(16, 3875858, true);
            this.tfSubject.multiline = true;
            this.tfSubject.wordWrap = true;
            this.tfSubject.autoSize = TextFieldAutoSize.NONE;
            this.tfSubject.width = BODY_W;
            this.tfSubject.x = BODY_X;
            this.tfSubject.y = 54;
            addChild(this.tfSubject);
            this.tfMetaFrom = MailArt.tf(11, 7032366, true);
            addChild(this.tfMetaFrom);
            this.tfMetaDate = MailArt.tf(11, 8019002);
            addChild(this.tfMetaDate);
            this.tfExpiry = MailArt.tf(11, 8019002);
            addChild(this.tfExpiry);
            this.divider = new Shape();
            addChild(this.divider);
            this.bodyViewport = new Sprite();
            this.bodyViewport.x = BODY_X;
            addChild(this.bodyViewport);
            this.bodyHolder = new Sprite();
            this.bodyViewport.addChild(this.bodyHolder);
            this.bodySbTrack = new Sprite();
            this.bodySbThumb = new Sprite();
            this.bodySbTrack.addChild(this.bodySbThumb);
            addChild(this.bodySbTrack);
            this.bodySbTrack.addEventListener(MouseEvent.MOUSE_DOWN, this.onBodyTrackDown, false, 0, true);
            this.emptyLetterLabel = MailArt.tf(13, 7032366);
            this.emptyLetterLabel.text = "Letters from the AQW Team will appear here.";
            this.emptyLetterLabel.multiline = true;
            this.emptyLetterLabel.wordWrap = true;
            this.emptyLetterLabel.autoSize = TextFieldAutoSize.NONE;
            this.emptyLetterLabel.width = BODY_W;
            addChild(this.emptyLetterLabel);
        }

        private function drawParchment():void
        {
            var _local_1:Graphics = this.parchment.graphics;
            _local_1.clear();
            var _local_2:Matrix = new Matrix();
            _local_2.createGradientBox(396, 372, (Math.PI / 2), 250, 44);
            _local_1.beginGradientFill(GradientType.LINEAR, [16182223, 15258789], [1, 1], [0, 0xFF], _local_2);
            _local_1.lineStyle(2, 9071162, 1, true);
            _local_1.drawRoundRect(250, 44, 396, 372, 16, 16);
            _local_1.endFill();
            _local_1.lineStyle(1, 13215594, 0.6, true);
            _local_1.drawRoundRect(254, 48, 388, 364, 12, 12);
        }

        private function isSelected(_arg_1:Object):Boolean
        {
            return ((!(this.selectedId == null)) && (_arg_1.id == this.selectedId));
        }

        private function selectMail(_arg_1:Object):void
        {
            if (_arg_1 == null)
            {
                return;
            };
            var _local_2:* = (!(this.selectedId == _arg_1.id));
            this.selectedId = _arg_1.id;
            try
            {
                this.hub.markRead(_arg_1);
            }
            catch(e:Error)
            {
            };
            if (_local_2)
            {
                this.bodyScrollY = 0;
                _arg_1.bodyErr = false;
            };
        }

        private function ensureSelection():Object
        {
            var _local_2:int;
            var _local_1:Array = this.hub.mails;
            if (this.selectedId != null)
            {
                _local_2 = 0;
                while (_local_2 < _local_1.length)
                {
                    if (_local_1[_local_2].id == this.selectedId)
                    {
                        return (_local_1[_local_2]);
                    };
                    _local_2++;
                };
            };
            _local_2 = 0;
            while (_local_2 < _local_1.length)
            {
                if (_local_1[_local_2].read != 1)
                {
                    this.selectMail(_local_1[_local_2]);
                    return (_local_1[_local_2]);
                };
                _local_2++;
            };
            if (_local_1.length > 0)
            {
                this.selectMail(_local_1[0]);
                return (_local_1[0]);
            };
            this.selectedId = null;
            return (null);
        }

        private function rebuildRows():void
        {
            var _local_7:int;
            var _local_8:int;
            var _local_9:MailRow;
            var _local_1:Array = this.hub.mails;
            var _local_2:int = _local_1.length;
            var _local_3:* = ((_local_2 * ROW_H) > LIST_H);
            var _local_4:int = (LIST_W - ((_local_3) ? 10 : 2));
            if (this.rows.length == 0)
            {
                _local_7 = int((Math.ceil((LIST_H / ROW_H)) + 1));
                _local_8 = 0;
                while (_local_8 < _local_7)
                {
                    _local_9 = new MailRow();
                    _local_9.visible = false;
                    _local_9.addEventListener(MouseEvent.CLICK, this.onRowClick, false, 0, true);
                    _local_9.addEventListener(MouseEvent.ROLL_OVER, this.onRowOver, false, 0, true);
                    _local_9.addEventListener(MouseEvent.ROLL_OUT, this.onRowOut, false, 0, true);
                    this.listHolder.addChild(_local_9);
                    this.rows.push(_local_9);
                    _local_8++;
                };
            };
            var _local_5:int = (_local_2 * ROW_H);
            var _local_6:int = (_local_5 - LIST_H);
            if (_local_6 < 0)
            {
                _local_6 = 0;
            };
            if (this.listScrollY > _local_6)
            {
                this.listScrollY = _local_6;
            };
            if (this.listScrollY < 0)
            {
                this.listScrollY = 0;
            };
            this.listRowW = _local_4;
            this.setListRect(_local_4);
            this.renderRows(true);
            this.updateListScrollbar(_local_5, _local_3);
            this.maybeLoadMore();
            this.emptyEnvelope.visible = (_local_2 == 0);
            this.emptyLabel.visible = (_local_2 == 0);
            if (_local_2 == 0)
            {
                this.emptyEnvelope.graphics.clear();
                MailArt.envelope(this.emptyEnvelope.graphics, 0, 0, 60, 40, false, false);
                this.emptyEnvelope.alpha = 0.35;
                this.emptyEnvelope.x = (LIST_X + Math.round(((LIST_W - 60) / 2)));
                this.emptyEnvelope.y = ((LIST_Y + Math.round(((LIST_H - 40) / 2))) - 14);
                this.emptyLabel.x = (LIST_X + Math.round(((LIST_W - this.emptyLabel.width) / 2)));
                this.emptyLabel.y = (this.emptyEnvelope.y + 50);
            };
        }

        private function renderRows(_arg_1:Boolean):void
        {
            var _local_5:MailRow;
            var _local_6:int;
            var _local_7:Object;
            var _local_2:int = int(int((this.listScrollY / ROW_H)));
            if (((!(_arg_1)) && (_local_2 == this.rowsFirst)))
            {
                return;
            };
            this.rowsFirst = _local_2;
            var _local_3:Array = this.hub.mails;
            var _local_4:int;
            while (_local_4 < this.rows.length)
            {
                _local_5 = this.rows[_local_4];
                _local_6 = (_local_2 + _local_4);
                if (_local_6 < _local_3.length)
                {
                    _local_7 = _local_3[_local_6];
                    _local_5.y = (_local_6 * ROW_H);
                    _local_5.bind(_local_7, this.listRowW, this.isSelected(_local_7), this.hub.isClaimed(_local_7), this.hub.hasRewards(_local_7));
                    _local_5.visible = true;
                }
                else
                {
                    if (_local_5.visible)
                    {
                        _local_5.setHover(false);
                        _local_5.visible = false;
                    };
                };
                _local_4++;
            };
        }

        private function updateListHeader():void
        {
            var _local_4:int;
            var _local_1:Array = this.hub.mails;
            var _local_2:int = _local_1.length;
            var _local_3:int;
            _local_4 = 0;
            while (_local_4 < _local_1.length)
            {
                if (_local_1[_local_4].read != 1)
                {
                    _local_3++;
                };
                _local_4++;
            };
            setRuns(this.tfListHeader, "Letters", this.fmtHeaderGold, (((" (" + _local_2) + ((this.hub.hasMore()) ? "+" : "")) + ")"), this.fmtHeaderCount);
            this.tfListUnread.visible = (_local_3 > 0);
            if (_local_3 > 0)
            {
                this.tfListUnread.text = (_local_3 + " unread");
                this.tfListUnread.x = Math.round(((240 - 10) - this.tfListUnread.width));
                this.tfListUnread.y = 52;
            };
        }

        private function onRowClick(_arg_1:MouseEvent):void
        {
            var _local_2:MailRow;
            var _local_3:Object;
            var _local_4:Boolean;
            try
            {
                _local_2 = (_arg_1.currentTarget as MailRow);
                if (((_local_2 == null) || (_local_2.mail == null)))
                {
                    return;
                };
                _local_3 = _local_2.mail;
                _local_4 = ((!(this.selectedId == null)) && (_local_3.id == this.selectedId));
                this.selectMail(_local_3);
                this.refresh();
                if ((((_local_4) && (_local_3.body == null)) && (_local_3.bodyErr)))
                {
                    _local_3.bodyErr = false;
                    this.bodyLoaded(_local_3);
                };
            }
            catch(err:Error)
            {
            };
        }

        private function onRowOver(_arg_1:MouseEvent):void
        {
            var _local_2:MailRow;
            try
            {
                _local_2 = (_arg_1.currentTarget as MailRow);
                if (_local_2 != null)
                {
                    _local_2.setHover(true);
                };
            }
            catch(err:Error)
            {
            };
        }

        private function onRowOut(_arg_1:MouseEvent):void
        {
            var _local_2:MailRow;
            try
            {
                _local_2 = (_arg_1.currentTarget as MailRow);
                if (_local_2 != null)
                {
                    _local_2.setHover(false);
                };
            }
            catch(err:Error)
            {
            };
        }

        private function updateListScrollbar(_arg_1:int, _arg_2:Boolean):void
        {
            this.sbTrack.x = ((LIST_X + LIST_W) - 6);
            this.sbTrack.y = LIST_Y;
            this.sbTrack.visible = _arg_2;
            if (!_arg_2)
            {
                return;
            };
            var _local_3:Graphics = this.sbTrack.graphics;
            _local_3.clear();
            _local_3.beginFill(0x1A1A1A);
            _local_3.drawRoundRect(0, 0, 6, LIST_H, 6, 6);
            _local_3.endFill();
            var _local_4:int = int(int(((LIST_H * LIST_H) / _arg_1)));
            if (_local_4 < 24)
            {
                _local_4 = 24;
            };
            if (_local_4 > LIST_H)
            {
                _local_4 = LIST_H;
            };
            this.listThumbH = _local_4;
            var _local_5:Graphics = this.sbThumb.graphics;
            _local_5.clear();
            var _local_6:Matrix = new Matrix();
            _local_6.createGradientBox(6, this.listThumbH, 0, 0, 0);
            _local_5.lineStyle(1, MailArt.TRIM, 1, true);
            _local_5.beginGradientFill(GradientType.LINEAR, [0x880000, 0xD80000, 0x880000], [1, 1, 1], [0, 127, 0xFF], _local_6);
            _local_5.drawRoundRect(0, 0, 6, this.listThumbH, 6, 6);
            _local_5.endFill();
            var _local_7:int = (_arg_1 - LIST_H);
            this.sbThumb.y = ((_local_7 > 0) ? int((((LIST_H - this.listThumbH) * this.listScrollY) / _local_7)) : 0);
        }

        private function getListPos():Number
        {
            return (this.listScrollY);
        }

        private function setListPos(_arg_1:Number):void
        {
            this.listScrollY = int(_arg_1);
            this.applyListScroll();
        }

        private function getListMax():Number
        {
            return (Math.max(0, ((this.hub.mails.length * ROW_H) - LIST_H)));
        }

        private function getBodyPos():Number
        {
            return (this.bodyScrollY);
        }

        private function setBodyPos(_arg_1:Number):void
        {
            this.bodyScrollY = _arg_1;
            this.applyBodyScroll();
        }

        private function getBodyMax():Number
        {
            return (Math.max(0, (this.bodyContentH - this.bodyVpH)));
        }

        private function getCardPos():Number
        {
            return (this.cardScrollY);
        }

        private function setCardPos(_arg_1:Number):void
        {
            this.cardScrollY = _arg_1;
            this.applyCardScroll();
        }

        private function getCardMax():Number
        {
            return (Math.max(0, (this.cardContentH - this.cardViewH)));
        }

        private function clampListScroll(_arg_1:int):void
        {
            if (this.listScrollY > _arg_1)
            {
                this.listScrollY = _arg_1;
            };
            if (this.listScrollY < 0)
            {
                this.listScrollY = 0;
            };
        }

        private function applyListScroll():void
        {
            this.listHolder.y = -(this.listScrollY);
            var _local_1:Array = this.hub.mails;
            var _local_2:int = (_local_1.length * ROW_H);
            var _local_3:int = (_local_2 - LIST_H);
            this.sbThumb.y = ((_local_3 > 0) ? int((((LIST_H - this.listThumbH) * this.listScrollY) / _local_3)) : 0);
            this.renderRows(false);
            this.maybeLoadMore();
        }

        private function setListRect(_arg_1:int):void
        {
            this.listRect.setTo(0, 0, _arg_1, LIST_H);
            this.listViewport.scrollRect = this.listRect;
            this.listHolder.y = -(this.listScrollY);
        }

        private function maybeLoadMore():void
        {
            var _local_1:int;
            try
            {
                if (!this.hub.hasMore())
                {
                    return;
                };
                _local_1 = ((this.hub.mails.length * ROW_H) - LIST_H);
                if (((_local_1 <= 0) || (this.listScrollY >= (_local_1 - ROW_H))))
                {
                    this.hub.loadMore();
                };
            }
            catch(e:Error)
            {
            };
        }

        private function onListTrackDown(_arg_1:MouseEvent):void
        {
            var _local_2:Array;
            var _local_3:int;
            var _local_4:int;
            try
            {
                _local_2 = this.hub.mails;
                _local_3 = (_local_2.length * ROW_H);
                _local_4 = (_local_3 - LIST_H);
                if (_local_4 <= 0)
                {
                    return;
                };
                if (_arg_1.target == this.sbThumb)
                {
                    this.dragMode = "list";
                    this.dragOff = _arg_1.localY;
                    this.dragStage = stage;
                    if (this.dragStage != null)
                    {
                        this.dragStage.addEventListener(MouseEvent.MOUSE_MOVE, this.onDragMove, false, 0, true);
                        this.dragStage.addEventListener(MouseEvent.MOUSE_UP, this.onDragUp, false, 0, true);
                    };
                }
                else
                {
                    this.listScrollY = (this.listScrollY + ((this.sbTrack.mouseY < this.sbThumb.y) ? -(LIST_H) : LIST_H));
                    this.clampListScroll(_local_4);
                    this.applyListScroll();
                };
            }
            catch(err:Error)
            {
            };
        }

        private function onDragMove(_arg_1:MouseEvent):void
        {
            var _local_2:Array;
            var _local_3:int;
            var _local_4:int;
            var _local_5:Number;
            var _local_6:Number;
            var _local_7:int;
            var _local_8:Number;
            var _local_9:Number;
            var _local_10:Number;
            var _local_11:Number;
            var _local_12:Number;
            var _local_13:Number;
            try
            {
                if (this.dragMode == "list")
                {
                    _local_2 = this.hub.mails;
                    _local_3 = (_local_2.length * ROW_H);
                    _local_4 = (_local_3 - LIST_H);
                    _local_5 = (LIST_H - this.listThumbH);
                    if (((_local_5 <= 0) || (_local_4 <= 0)))
                    {
                        return;
                    };
                    _local_6 = (this.sbTrack.globalToLocal(new Point(_arg_1.stageX, _arg_1.stageY)).y - this.dragOff);
                    if (_local_6 < 0)
                    {
                        _local_6 = 0;
                    }
                    else
                    {
                        if (_local_6 > _local_5)
                        {
                            _local_6 = _local_5;
                        };
                    };
                    _local_7 = int(int(((_local_6 / _local_5) * _local_4)));
                    if (_local_7 == this.listScrollY)
                    {
                        return;
                    };
                    this.listScrollY = _local_7;
                    this.applyListScroll();
                }
                else
                {
                    if (this.dragMode == "body")
                    {
                        _local_8 = (this.bodyContentH - this.bodyVpH);
                        _local_9 = (this.bodyVpH - this.bodyThumbH);
                        if (((_local_9 <= 0) || (_local_8 <= 0)))
                        {
                            return;
                        };
                        _local_10 = (this.bodySbTrack.mouseY - this.dragOff);
                        if (_local_10 < 0)
                        {
                            _local_10 = 0;
                        }
                        else
                        {
                            if (_local_10 > _local_9)
                            {
                                _local_10 = _local_9;
                            };
                        };
                        this.bodyScrollY = int(((_local_10 / _local_9) * _local_8));
                        this.applyBodyScroll();
                    }
                    else
                    {
                        if (this.dragMode == "cards")
                        {
                            _local_11 = (this.cardContentH - this.cardViewH);
                            _local_12 = (this.cardViewH - this.cardThumbH);
                            if ((((_local_12 <= 0) || (_local_11 <= 0)) || (this.cardSbTrack == null)))
                            {
                                return;
                            };
                            _local_13 = (this.cardSbTrack.mouseY - this.dragOff);
                            if (_local_13 < 0)
                            {
                                _local_13 = 0;
                            }
                            else
                            {
                                if (_local_13 > _local_12)
                                {
                                    _local_13 = _local_12;
                                };
                            };
                            this.cardScrollY = int(((_local_13 / _local_12) * _local_11));
                            this.applyCardScroll();
                        };
                    };
                };
            }
            catch(err:Error)
            {
            };
        }

        private function onDragUp(_arg_1:MouseEvent):void
        {
            try
            {
                this.removeDragListeners();
                this.dragMode = "";
            }
            catch(err:Error)
            {
            };
        }

        private function removeDragListeners():void
        {
            if (this.dragStage != null)
            {
                this.dragStage.removeEventListener(MouseEvent.MOUSE_MOVE, this.onDragMove);
                this.dragStage.removeEventListener(MouseEvent.MOUSE_UP, this.onDragUp);
                this.dragStage = null;
            };
        }

        private function hookWheel():void
        {
            if (((!(this.wheelStage == null)) || (stage == null)))
            {
                return;
            };
            this.wheelStage = stage;
            this.wheelStage.addEventListener(MouseEvent.MOUSE_WHEEL, this.onWheel, true, 0, true);
        }

        private function unhookWheel():void
        {
            if (this.wheelStage == null)
            {
                return;
            };
            this.wheelStage.removeEventListener(MouseEvent.MOUSE_WHEEL, this.onWheel, true);
            this.wheelStage = null;
        }

        private function onAddedToStage(_arg_1:Event):void
        {
            try
            {
                removeEventListener(Event.ADDED_TO_STAGE, this.onAddedToStage);
                this.hookWheel();
            }
            catch(err:Error)
            {
            };
        }

        private function onWheel(_arg_1:MouseEvent):void
        {
            var _local_2:DisplayObject;
            var _local_3:Point;
            var _local_4:Array;
            var _local_5:int;
            var _local_6:int;
            var _local_7:Number;
            var _local_8:Point;
            if (this.destroyed)
            {
                return;
            };
            try
            {
                _local_2 = (_arg_1.target as DisplayObject);
                if (((_local_2 == null) || (!(contains(_local_2)))))
                {
                    return;
                };
                _local_3 = globalToLocal(new Point(_arg_1.stageX, _arg_1.stageY));
                if (((((_local_3.x >= LIST_X) && (_local_3.x < (LIST_X + LIST_W))) && (_local_3.y >= LIST_Y)) && (_local_3.y < (LIST_Y + LIST_H))))
                {
                    _local_4 = this.hub.mails;
                    _local_5 = (_local_4.length * ROW_H);
                    _local_6 = (_local_5 - LIST_H);
                    if (_local_6 > 0)
                    {
                        this.listScrollY = (this.listScrollY - (_arg_1.delta * int((ROW_H / 3))));
                        this.clampListScroll(_local_6);
                        this.applyListScroll();
                    };
                    _arg_1.stopPropagation();
                }
                else
                {
                    if ((((((this.bodyViewport.visible) && (_local_3.x >= BODY_X)) && (_local_3.x < ((BODY_X + BODY_W) + 10))) && (_local_3.y >= this.bodyViewport.y)) && (_local_3.y < (this.bodyViewport.y + this.bodyVpH))))
                    {
                        _local_7 = (this.bodyContentH - this.bodyVpH);
                        if (_local_7 > 0)
                        {
                            this.bodyScrollY = (this.bodyScrollY - (_arg_1.delta * 12));
                            if (this.bodyScrollY < 0)
                            {
                                this.bodyScrollY = 0;
                            };
                            if (this.bodyScrollY > _local_7)
                            {
                                this.bodyScrollY = _local_7;
                            };
                            this.applyBodyScroll();
                        };
                        _arg_1.stopPropagation();
                    }
                    else
                    {
                        if (((!(this.cardSbTrack == null)) && (!(this.tray == null))))
                        {
                            _local_8 = this.tray.globalToLocal(new Point(_arg_1.stageX, _arg_1.stageY));
                            if (((((_local_8.x >= 0) && (_local_8.x < 380)) && (_local_8.y >= 22)) && (_local_8.y < (22 + this.cardViewH))))
                            {
                                this.cardScrollY = (this.cardScrollY - (_arg_1.delta * 27));
                                this.clampCardScroll();
                                this.applyCardScroll();
                                _arg_1.stopPropagation();
                            };
                        };
                    };
                };
            }
            catch(err:Error)
            {
            };
        }

        private function trayTopFor(_arg_1:Object):Number
        {
            var _local_2:int;
            var _local_3:int;
            var _local_4:Number;
            if (((!(_arg_1.att == null)) && (_arg_1.att.length > 0)))
            {
                _local_2 = _arg_1.att.length;
                _local_3 = int(Math.ceil((_local_2 / 5)));
                if (_local_3 < 1)
                {
                    _local_3 = 1;
                };
                if (_local_3 > 2)
                {
                    _local_3 = 2;
                };
                _local_4 = ((22 + (_local_3 * 80)) + 40);
                return (410 - _local_4);
            };
            return (410);
        }

        private function rebuildLetterPane(_arg_1:Object):void
        {
            this.clearBodyContent();
            this.clearTray();
            this.paneM = _arg_1;
            this.cardScrollY = 0;
            if (_arg_1 == null)
            {
                this.tfSubject.visible = false;
                this.tfMetaFrom.visible = false;
                this.tfMetaDate.visible = false;
                this.tfExpiry.visible = false;
                this.divider.visible = false;
                this.bodyViewport.visible = false;
                this.bodySbTrack.visible = false;
                this.emptyLetterLabel.visible = true;
                this.emptyLetterLabel.height = (this.emptyLetterLabel.textHeight + 4);
                this.emptyLetterLabel.x = (BODY_X + Math.round(((BODY_W - this.emptyLetterLabel.width) / 2)));
                this.emptyLetterLabel.y = (44 + Math.round(((372 - this.emptyLetterLabel.height) / 2)));
                return;
            };
            this.emptyLetterLabel.visible = false;
            this.tfSubject.visible = true;
            this.tfMetaFrom.visible = true;
            this.tfMetaDate.visible = true;
            this.divider.visible = true;
            this.bodyViewport.visible = true;
            var _local_2:String = ((_arg_1.subj != null) ? String(_arg_1.subj) : "");
            this.tfSubject.text = _local_2;
            MailArt.cover(this.tfSubject);
            clampLines(this.tfSubject, _local_2, 2);
            var _local_3:Number = ((this.tfSubject.y + this.tfSubject.height) + 4);
            setRuns(this.tfMetaFrom, "From: ", this.fmtFromLabel, ((_arg_1.from != null) ? String(_arg_1.from) : ""), this.fmtFromName);
            MailArt.cover(this.tfMetaFrom);
            MailArt.fit(this.tfMetaFrom, BODY_W);
            this.tfMetaFrom.x = BODY_X;
            this.tfMetaFrom.y = _local_3;
            this.tfMetaDate.text = ("  ·  " + MailArt.dateLong(Number(_arg_1.sent)));
            this.tfMetaDate.x = (this.tfMetaFrom.x + this.tfMetaFrom.width);
            this.tfMetaDate.y = _local_3;
            var _local_4:Number = Math.max(this.tfMetaFrom.height, this.tfMetaDate.height);
            if ((this.tfMetaDate.x + this.tfMetaDate.width) > (BODY_X + BODY_W))
            {
                this.tfMetaDate.text = MailArt.dateLong(Number(_arg_1.sent));
                this.tfMetaDate.x = BODY_X;
                this.tfMetaDate.y = (_local_3 + _local_4);
            };
            var _local_5:Number = (this.tfMetaDate.x + this.tfMetaDate.width);
            if (_arg_1.exp != null)
            {
                this.tfExpiry.visible = true;
                this.tfExpiry.text = MailArt.expiryText(Number(_arg_1.exp));
                this.tfExpiry.textColor = ((MailArt.soon(Number(_arg_1.exp))) ? 11680286 : 8019002);
                this.tfExpiry.x = Math.round((632 - this.tfExpiry.width));
                this.tfExpiry.y = this.tfMetaDate.y;
                if (this.tfExpiry.x < (_local_5 + 12))
                {
                    this.tfExpiry.y = (this.tfMetaDate.y + _local_4);
                };
            }
            else
            {
                this.tfExpiry.visible = false;
            };
            var _local_6:Number = (this.tfMetaDate.y + _local_4);
            if (((this.tfExpiry.visible) && ((this.tfExpiry.y + _local_4) > _local_6)))
            {
                _local_6 = (this.tfExpiry.y + _local_4);
            };
            var _local_7:Number = (_local_6 + 6);
            this.divider.graphics.clear();
            this.divider.graphics.lineStyle(1, 11570519, 1, true);
            this.divider.graphics.moveTo(264, _local_7);
            this.divider.graphics.lineTo(632, _local_7);
            var _local_8:Number = 448;
            this.divider.graphics.beginFill(11570519);
            this.divider.graphics.moveTo(_local_8, (_local_7 - 3));
            this.divider.graphics.lineTo((_local_8 + 3), _local_7);
            this.divider.graphics.lineTo(_local_8, (_local_7 + 3));
            this.divider.graphics.lineTo((_local_8 - 3), _local_7);
            this.divider.graphics.lineTo(_local_8, (_local_7 - 3));
            this.divider.graphics.endFill();
            var _local_9:Number = this.trayTopFor(_arg_1);
            var _local_10:Number = (_local_7 + 10);
            this.bodyViewport.y = _local_10;
            this.bodyVpH = Math.max(0, ((_local_9 - 8) - _local_10));
            this.buildBodyContent(_arg_1);
            this.buildTrayIfAny(_arg_1);
        }

        private function clearBodyContent():void
        {
            var _local_1:int;
            var _local_2:Loader;
            var _local_3:DisplayObject;
            _local_1 = 0;
            while (_local_1 < this.loaders.length)
            {
                _local_2 = this.loaders[_local_1];
                try
                {
                    _local_2.contentLoaderInfo.removeEventListener(Event.COMPLETE, this.onImageComplete);
                    _local_2.contentLoaderInfo.removeEventListener(IOErrorEvent.IO_ERROR, this.onImageError);
                    _local_2.contentLoaderInfo.removeEventListener(SecurityErrorEvent.SECURITY_ERROR, this.onImageError);
                    _local_2.close();
                }
                catch(e:Error)
                {
                };
                try
                {
                    _local_2.unloadAndStop(true);
                }
                catch(e2:Error)
                {
                };
                _local_1++;
            };
            this.loaders = [];
            this.imgMeta = new Dictionary();
            while (this.bodyHolder.numChildren > 0)
            {
                _local_3 = this.bodyHolder.getChildAt(0);
                if ((_local_3 is TextField))
                {
                    TextField(_local_3).removeEventListener(TextEvent.LINK, this.onBodyLink);
                };
                this.bodyHolder.removeChildAt(0);
            };
            this.bodyContentH = 0;
            this.bodyScrollY = 0;
        }

        private function buildBodyContent(m:Object):void
        {
            var i:int;
            var waitText:String;
            var tfWait:TextField;
            var b:Object;
            if (m.body == null)
            {
                if (((!(m.bodyErr)) && (!(m.bodyGone))))
                {
                    this.hub.loadBody(m);
                };
                waitText = ((m.bodyGone) ? "This letter is no longer available." : ((m.bodyErr) ? "This letter couldn't be loaded right now. Click it again to retry." : "Loading letter…"));
                tfWait = this.buildTextBlock(waitText);
                tfWait.alpha = 0.6;
                this.bodyHolder.addChild(tfWait);
                this.relayoutBody();
                return;
            };
            var blocks:Array = [];
            try
            {
                blocks = MailArt.bbBlocks(String(m.body));
            }
            catch(e:Error)
            {
                blocks = [];
            };
            i = 0;
            while (i < blocks.length)
            {
                b = blocks[i];
                if (b.t == "text")
                {
                    this.bodyHolder.addChild(this.buildTextBlock(String(b.html)));
                }
                else
                {
                    if (b.t == "img")
                    {
                        this.bodyHolder.addChild(this.buildImageBlock(String(b.url)));
                    };
                };
                i = (i + 1);
            };
            this.relayoutBody();
        }

        private function buildTextBlock(_arg_1:String):TextField
        {
            var _local_2:TextField = new TextField();
            _local_2.embedFonts = MailArt.embedded();
            if (_local_2.embedFonts)
            {
                _local_2.antiAliasType = AntiAliasType.ADVANCED;
            };
            _local_2.multiline = true;
            _local_2.wordWrap = true;
            _local_2.width = 356;
            _local_2.selectable = false;
            _local_2.mouseEnabled = true;
            _local_2.autoSize = TextFieldAutoSize.NONE;
            var _local_3:TextFormat = MailArt.fmt(12, 2759178);
            _local_3.leading = 3;
            _local_2.defaultTextFormat = _local_3;
            _local_2.htmlText = MailArt.embedHtml(_arg_1);
            MailArt.cover(_local_2);
            _local_2.height = (_local_2.textHeight + 4);
            _local_2.addEventListener(TextEvent.LINK, this.onBodyLink, false, 0, true);
            return (_local_2);
        }

        private function onBodyLink(_arg_1:TextEvent):void
        {
            var _local_2:String;
            try
            {
                _local_2 = _arg_1.text;
                if (((!(_local_2 == null)) && ((_local_2.indexOf("http://") == 0) || (_local_2.indexOf("https://") == 0))))
                {
                    navigateToURL(new URLRequest(_local_2), "_blank");
                };
            }
            catch(err:Error)
            {
            };
        }

        private function buildImageBlock(_arg_1:String):Sprite
        {
            var _local_5:Loader;
            var _local_2:Sprite = new Sprite();
            var _local_3:Shape = new Shape();
            _local_3.graphics.beginFill(14271898);
            _local_3.graphics.drawRoundRect(0, 0, 356, 120, 8, 8);
            _local_3.graphics.endFill();
            _local_2.addChild(_local_3);
            var _local_4:TextField = MailArt.tf(11, 8019002);
            _local_4.text = "Loading image…";
            _local_4.x = Math.round(((356 - _local_4.width) / 2));
            _local_4.y = Math.round(((120 - _local_4.height) / 2));
            _local_2.addChild(_local_4);
            try
            {
                _local_5 = new Loader();
                _local_5.contentLoaderInfo.addEventListener(Event.COMPLETE, this.onImageComplete, false, 0, true);
                _local_5.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR, this.onImageError, false, 0, true);
                _local_5.contentLoaderInfo.addEventListener(SecurityErrorEvent.SECURITY_ERROR, this.onImageError, false, 0, true);
                this.loaders.push(_local_5);
                this.imgMeta[_local_5] = {
                    "holder":_local_2,
                    "placeholder":_local_3,
                    "tf":_local_4
                };
                _local_5.load(new URLRequest(_arg_1), new LoaderContext(false));
            }
            catch(e:Error)
            {
            };
            return (_local_2);
        }

        private function onImageComplete(_arg_1:Event):void
        {
            var _local_2:LoaderInfo;
            var _local_3:Loader;
            var _local_4:Object;
            var _local_5:int;
            var _local_6:Sprite;
            var _local_7:DisplayObject;
            var _local_8:Number;
            var _local_9:Number;
            var _local_10:Number;
            var _local_11:Shape;
            try
            {
                _local_2 = LoaderInfo(_arg_1.target);
                _local_3 = _local_2.loader;
                _local_4 = this.imgMeta[_local_3];
                if (_local_4 == null)
                {
                    return;
                };
                delete this.imgMeta[_local_3];
                _local_5 = this.loaders.indexOf(_local_3);
                if (_local_5 > -1)
                {
                    this.loaders.splice(_local_5, 1);
                };
                _local_6 = _local_4.holder;
                if (_local_6.parent == null)
                {
                    return;
                };
                if ((((!(String(_local_2.contentType).indexOf("image/") == 0)) || (!(_local_2.width > 0))) || (!(_local_2.height > 0))))
                {
                    try
                    {
                        _local_3.unloadAndStop();
                    }
                    catch(eU:Error)
                    {
                    };
                    this.imgMeta[_local_3] = _local_4;
                    this.onImageError(_arg_1);
                    return;
                };
                _local_7 = _local_3;
                _local_8 = _local_2.width;
                _local_9 = _local_2.height;
                _local_10 = Math.min(1, (356 / _local_8), (240 / _local_9));
                _local_7.scaleX = (_local_7.scaleY = _local_10);
                _local_7.x = Math.round(((356 - (_local_8 * _local_10)) / 2));
                _local_7.y = 0;
                if (_local_4.placeholder.parent != null)
                {
                    _local_6.removeChild(_local_4.placeholder);
                };
                if (_local_4.tf.parent != null)
                {
                    _local_6.removeChild(_local_4.tf);
                };
                _local_6.addChild(_local_7);
                _local_11 = new Shape();
                _local_11.graphics.lineStyle(1, 9071162, 1, true);
                _local_11.graphics.drawRect(_local_7.x, 0, (_local_8 * _local_10), (_local_9 * _local_10));
                _local_6.addChild(_local_11);
                this.relayoutBody();
            }
            catch(err:Error)
            {
            };
        }

        private function onImageError(_arg_1:Event):void
        {
            var _local_2:LoaderInfo;
            var _local_3:Loader;
            var _local_4:Object;
            var _local_5:int;
            var _local_6:Sprite;
            var _local_7:Shape;
            var _local_8:TextField;
            try
            {
                _local_2 = LoaderInfo(_arg_1.target);
                _local_3 = _local_2.loader;
                _local_4 = this.imgMeta[_local_3];
                if (_local_4 == null)
                {
                    return;
                };
                delete this.imgMeta[_local_3];
                _local_5 = this.loaders.indexOf(_local_3);
                if (_local_5 > -1)
                {
                    this.loaders.splice(_local_5, 1);
                };
                _local_6 = _local_4.holder;
                if (_local_6.parent == null)
                {
                    return;
                };
                _local_7 = _local_4.placeholder;
                _local_7.graphics.clear();
                _local_7.graphics.beginFill(14271898);
                _local_7.graphics.drawRoundRect(0, 0, 356, 40, 8, 8);
                _local_7.graphics.endFill();
                _local_8 = _local_4.tf;
                _local_8.text = "Image unavailable";
                _local_8.x = Math.round(((356 - _local_8.width) / 2));
                _local_8.y = Math.round(((40 - _local_8.height) / 2));
                this.relayoutBody();
            }
            catch(err:Error)
            {
            };
        }

        private function relayoutBody():void
        {
            var _local_3:int;
            var _local_4:DisplayObject;
            var _local_1:Number = 0;
            var _local_2:int = this.bodyHolder.numChildren;
            _local_3 = 0;
            while (_local_3 < _local_2)
            {
                _local_4 = this.bodyHolder.getChildAt(_local_3);
                _local_4.y = _local_1;
                _local_1 = (_local_1 + (_local_4.height + 8));
                _local_3++;
            };
            if (_local_2 > 0)
            {
                _local_1 = (_local_1 - 8);
            };
            this.bodyContentH = _local_1;
            this.layoutBodyScrollbar();
        }

        private function layoutBodyScrollbar():void
        {
            var _local_1:Number = this.bodyVpH;
            var _local_2:Boolean = ((this.bodyContentH > _local_1) && (_local_1 > 0));
            this.bodySbTrack.visible = _local_2;
            if (!_local_2)
            {
                if (this.bodyScrollY != 0)
                {
                    this.bodyScrollY = 0;
                };
                this.bodyViewport.scrollRect = new Rectangle(0, 0, BODY_W, _local_1);
                this.bodyHolder.y = 0;
                return;
            };
            var _local_3:Number = (this.bodyContentH - _local_1);
            if (this.bodyScrollY > _local_3)
            {
                this.bodyScrollY = _local_3;
            };
            if (this.bodyScrollY < 0)
            {
                this.bodyScrollY = 0;
            };
            this.bodyViewport.scrollRect = new Rectangle(0, 0, BODY_W, _local_1);
            this.bodyHolder.y = -(this.bodyScrollY);
            this.bodySbTrack.x = 634;
            this.bodySbTrack.y = this.bodyViewport.y;
            var _local_4:Graphics = this.bodySbTrack.graphics;
            _local_4.clear();
            _local_4.beginFill(14206106);
            _local_4.drawRoundRect(0, 0, 6, _local_1, 6, 6);
            _local_4.endFill();
            var _local_5:int = int(int(((_local_1 * _local_1) / this.bodyContentH)));
            if (_local_5 < 24)
            {
                _local_5 = 24;
            };
            if (_local_5 > _local_1)
            {
                _local_5 = _local_1;
            };
            this.bodyThumbH = _local_5;
            var _local_6:Graphics = this.bodySbThumb.graphics;
            _local_6.clear();
            _local_6.beginFill(9071162);
            _local_6.drawRoundRect(0, 0, 6, this.bodyThumbH, 6, 6);
            _local_6.endFill();
            this.bodySbThumb.y = int((((_local_1 - this.bodyThumbH) * this.bodyScrollY) / _local_3));
        }

        private function applyBodyScroll():void
        {
            var _local_1:Number;
            this.bodyHolder.y = -(this.bodyScrollY);
            if (this.bodyThumbH > 0)
            {
                _local_1 = (this.bodyContentH - this.bodyVpH);
                this.bodySbThumb.y = ((_local_1 > 0) ? int((((this.bodyVpH - this.bodyThumbH) * this.bodyScrollY) / _local_1)) : 0);
            };
        }

        private function onBodyTrackDown(_arg_1:MouseEvent):void
        {
            var _local_2:Number;
            try
            {
                _local_2 = (this.bodyContentH - this.bodyVpH);
                if (_local_2 <= 0)
                {
                    return;
                };
                if (_arg_1.target == this.bodySbThumb)
                {
                    this.dragMode = "body";
                    this.dragOff = (this.bodySbTrack.mouseY - this.bodySbThumb.y);
                    this.dragStage = stage;
                    if (this.dragStage != null)
                    {
                        this.dragStage.addEventListener(MouseEvent.MOUSE_MOVE, this.onDragMove, false, 0, true);
                        this.dragStage.addEventListener(MouseEvent.MOUSE_UP, this.onDragUp, false, 0, true);
                    };
                }
                else
                {
                    this.bodyScrollY = (this.bodyScrollY + ((this.bodySbTrack.mouseY < this.bodySbThumb.y) ? -(this.bodyVpH) : this.bodyVpH));
                    if (this.bodyScrollY < 0)
                    {
                        this.bodyScrollY = 0;
                    };
                    if (this.bodyScrollY > _local_2)
                    {
                        this.bodyScrollY = _local_2;
                    };
                    this.applyBodyScroll();
                };
            }
            catch(err:Error)
            {
            };
        }

        private function clearTray():void
        {
            var _local_1:int;
            if (this.blockedTip)
            {
                this.blockedTip = false;
                try
                {
                    this.rootClass.ui.ToolTip.close();
                }
                catch(eT:Error)
                {
                };
            };
            _local_1 = 0;
            while (_local_1 < this.cards.length)
            {
                if (this.cards[_local_1] != null)
                {
                    MailCard(this.cards[_local_1]).destroy();
                };
                _local_1++;
            };
            this.cards = [];
            this.trayM = null;
            this.trayMailId = null;
            if (this.dragMode == "cards")
            {
                this.removeDragListeners();
                this.dragMode = "";
            };
            if (this.cardSbTrack != null)
            {
                this.cardSbTrack.removeEventListener(MouseEvent.MOUSE_DOWN, this.onCardTrackDown);
                this.cardSbTrack = null;
                this.cardSbThumb = null;
            };
            if (this.cardTouch != null)
            {
                this.cardTouch.detach();
                this.cardTouch = null;
            };
            this.cardView = null;
            this.cardHolder = null;
            if (this.trayClaimBtn != null)
            {
                this.trayClaimBtn.removeEventListener(MouseEvent.CLICK, this.onClaimClick);
                this.trayClaimBtn.removeEventListener(MouseEvent.ROLL_OVER, this.onClaimBlockedOver);
                this.trayClaimBtn.removeEventListener(MouseEvent.ROLL_OUT, this.onClaimBlockedOut);
                this.trayClaimBtn = null;
            };
            if (this.tray != null)
            {
                if (this.tray.parent != null)
                {
                    this.tray.parent.removeChild(this.tray);
                };
                this.tray = null;
            };
            this.tfTrayLabel = null;
            this.tfTrayStatus = null;
        }

        private function buildTrayIfAny(_arg_1:Object):void
        {
            if (((!(_arg_1.att == null)) && (_arg_1.att.length > 0)))
            {
                this.buildTray(_arg_1);
            };
        }

        private function buildTray(_arg_1:Object):void
        {
            var _local_6:Number;
            var _local_2:int = _arg_1.att.length;
            var _local_3:int = int(Math.ceil((_local_2 / 5)));
            if (_local_3 < 1)
            {
                _local_3 = 1;
            };
            if (_local_3 > 2)
            {
                _local_3 = 2;
            };
            var _local_4:Number = ((22 + (_local_3 * 80)) + 40);
            this.tray = new Sprite();
            this.tray.x = 258;
            this.tray.y = (410 - _local_4);
            addChild(this.tray);
            var _local_5:Graphics = this.tray.graphics;
            _local_5.beginFill(2825488, 0.92);
            _local_5.lineStyle(1, MailArt.TRIM, 1, true);
            _local_5.drawRoundRect(0, 0, 380, _local_4, 12, 12);
            _local_5.endFill();
            this.trayM = _arg_1;
            this.trayMailId = _arg_1.id;
            this.trayClaimed = this.hub.isClaimed(_arg_1);
            this.tfTrayLabel = MailArt.tf(11, MailArt.GOLD, true);
            this.tray.addChild(this.tfTrayLabel);
            if (this.trayClaimed)
            {
                this.tfTrayLabel.textColor = 8181372;
                this.tfTrayLabel.text = "Attachments — all claimed";
            }
            else
            {
                setRuns(this.tfTrayLabel, "Attachments", this.fmtTrayLabelGold, ((" (" + _local_2) + ")"), this.fmtTrayLabelCount);
            };
            this.tfTrayLabel.x = 10;
            this.tfTrayLabel.y = 5;
            this.cards = new Array(_local_2);
            this.cardView = new Sprite();
            this.cardView.y = 22;
            this.tray.addChild(this.cardView);
            this.cardHolder = new Sprite();
            this.cardView.addChild(this.cardHolder);
            this.cardViewH = (_local_3 * 80);
            this.cardContentH = (Math.ceil((_local_2 / 5)) * 80);
            if (this.cardContentH > this.cardViewH)
            {
                this.buildCardScroll();
            }
            else
            {
                this.ensureCards();
            };
            this.tfTrayStatus = MailArt.tf(11, 0xBBBBBB);
            this.tfTrayStatus.multiline = true;
            this.tfTrayStatus.wordWrap = true;
            this.tfTrayStatus.autoSize = TextFieldAutoSize.NONE;
            this.tfTrayStatus.width = 220;
            this.tfTrayStatus.x = 10;
            this.tfTrayStatus.y = (_local_4 - 36);
            this.tray.addChild(this.tfTrayStatus);
            if (!this.trayClaimed)
            {
                this.trayClaimBtn = MailArt.button("Claim All", 118, 30, "green");
                this.trayClaimBtn.x = (380 - 128);
                this.trayClaimBtn.y = (_local_4 - 36);
                this.tray.addChild(this.trayClaimBtn);
                _local_6 = (((this.cardView.y + this.cardViewH) + this.trayClaimBtn.y) / 2);
                TouchTargets.pad(this.trayClaimBtn, 0, 0, new Rectangle(-10000, _local_6, 20000, ((_local_4 + 14) - _local_6)));
                this.trayClaimBtn.addEventListener(MouseEvent.CLICK, this.onClaimClick, false, 0, true);
            };
            this.updateTrayState(_arg_1);
        }

        private function updateTrayState(m:Object):void
        {
            var claimed:Boolean = this.hub.isClaimed(m);
            var info:Object;
            if (!claimed)
            {
                try
                {
                    info = this.hub.spaceInfo(m);
                }
                catch(e:Error)
                {
                    info = null;
                };
            };
            var statusText:String = "";
            var statusColor:uint = 0xBBBBBB;
            if (m.claimMsg != null)
            {
                statusText = String(m.claimMsg);
                statusColor = 16739163;
            }
            else
            {
                if (claimed)
                {
                    statusText = "All rewards claimed.";
                    statusColor = 8181372;
                }
                else
                {
                    if (m.busy == true)
                    {
                        statusText = "Claiming…";
                    }
                    else
                    {
                        if (info != null)
                        {
                            statusText = ((info.text != null) ? String(info.text) : "");
                            statusColor = ((info.color != null) ? uint(info.color) : 0xBBBBBB);
                        };
                    };
                };
            };
            clampLines(this.tfTrayStatus, statusText, 2);
            this.tfTrayStatus.textColor = statusColor;
            if (this.trayClaimBtn == null)
            {
                return;
            };
            this.trayClaimBtn.removeEventListener(MouseEvent.ROLL_OVER, this.onClaimBlockedOver);
            this.trayClaimBtn.removeEventListener(MouseEvent.ROLL_OUT, this.onClaimBlockedOut);
            var spaceOk:Boolean = ((info == null) || (!(info.ok == false)));
            if (((spaceOk) && (this.blockedTip)))
            {
                this.blockedTip = false;
                try
                {
                    this.rootClass.ui.ToolTip.close();
                }
                catch(eT:Error)
                {
                };
            };
            if (m.busy == true)
            {
                MailArt.setButton(this.trayClaimBtn, false, "Claiming…");
            }
            else
            {
                if (!spaceOk)
                {
                    MailArt.setButton(this.trayClaimBtn, false, "Claim All");
                    this.trayClaimBtn.addEventListener(MouseEvent.ROLL_OVER, this.onClaimBlockedOver, false, 0, true);
                    this.trayClaimBtn.addEventListener(MouseEvent.ROLL_OUT, this.onClaimBlockedOut, false, 0, true);
                }
                else
                {
                    MailArt.setButton(this.trayClaimBtn, true, "Claim All");
                };
            };
        }

        private function cardFirst():int
        {
            return (int((this.cardScrollY / 80)) * 5);
        }

        private function cardLast():int
        {
            return (Math.min(this.cards.length, ((int((((this.cardScrollY + this.cardViewH) - 1) / 80)) + 1) * 5)));
        }

        private function ensureCards():void
        {
            var _local_3:MailCard;
            if ((((this.cardView == null) || (this.trayM == null)) || (this.trayM.att == null)))
            {
                return;
            };
            var _local_1:int = this.cardLast();
            var _local_2:int = this.cardFirst();
            while (_local_2 < _local_1)
            {
                if (!((!(this.cards[_local_2] == null)) || (this.trayM.att[_local_2] == null)))
                {
                    _local_3 = new MailCard(this.rootClass, this.trayM.att[_local_2], _local_2);
                    _local_3.x = (CARD_X0 + ((_local_2 % 5) * 72));
                    _local_3.y = (int((_local_2 / 5)) * 80);
                    this.cardHolder.addChild(_local_3);
                    this.cards[_local_2] = _local_3;
                };
                _local_2++;
            };
        }

        private function buildCardScroll():void
        {
            this.cardSbTrack = new Sprite();
            this.cardSbThumb = new Sprite();
            this.cardSbTrack.addChild(this.cardSbThumb);
            this.cardSbTrack.x = 370;
            this.cardSbTrack.y = 22;
            this.tray.addChild(this.cardSbTrack);
            var _local_1:Graphics = this.cardSbTrack.graphics;
            _local_1.beginFill(0x1A1A1A);
            _local_1.drawRoundRect(0, 0, 6, this.cardViewH, 6, 6);
            _local_1.endFill();
            this.cardThumbH = Math.max(24, int(((this.cardViewH * this.cardViewH) / this.cardContentH)));
            var _local_2:Matrix = new Matrix();
            _local_2.createGradientBox(6, this.cardThumbH, 0, 0, 0);
            var _local_3:Graphics = this.cardSbThumb.graphics;
            _local_3.lineStyle(1, MailArt.TRIM, 1, true);
            _local_3.beginGradientFill(GradientType.LINEAR, [0x880000, 0xD80000, 0x880000], [1, 1, 1], [0, 127, 0xFF], _local_2);
            _local_3.drawRoundRect(0, 0, 6, this.cardThumbH, 6, 6);
            _local_3.endFill();
            this.cardSbTrack.addEventListener(MouseEvent.MOUSE_DOWN, this.onCardTrackDown, false, 0, true);
            this.cardTouch = TouchScroll.attach(this.cardView, this.getCardPos, this.setCardPos, this.getCardMax);
            this.clampCardScroll();
            this.applyCardScroll();
        }

        private function clampCardScroll():void
        {
            var _local_1:Number = (this.cardContentH - this.cardViewH);
            if (this.cardScrollY > _local_1)
            {
                this.cardScrollY = _local_1;
            };
            if (this.cardScrollY < 0)
            {
                this.cardScrollY = 0;
            };
        }

        private function applyCardScroll():void
        {
            if (((this.cardView == null) || (this.cardSbThumb == null)))
            {
                return;
            };
            var _local_1:Number = (this.cardContentH - this.cardViewH);
            if (this.cardView.scrollRect == null)
            {
                this.cardView.scrollRect = new Rectangle(0, 0, 368, this.cardViewH);
            };
            this.cardHolder.y = -(this.cardScrollY);
            this.cardSbThumb.y = ((_local_1 > 0) ? int((((this.cardViewH - this.cardThumbH) * this.cardScrollY) / _local_1)) : 0);
            this.ensureCards();
        }

        private function onCardTrackDown(_arg_1:MouseEvent):void
        {
            try
            {
                if ((this.cardContentH - this.cardViewH) <= 0)
                {
                    return;
                };
                if (_arg_1.target == this.cardSbThumb)
                {
                    this.dragMode = "cards";
                    this.dragOff = (this.cardSbTrack.mouseY - this.cardSbThumb.y);
                    this.dragStage = stage;
                    if (this.dragStage != null)
                    {
                        this.dragStage.addEventListener(MouseEvent.MOUSE_MOVE, this.onDragMove, false, 0, true);
                        this.dragStage.addEventListener(MouseEvent.MOUSE_UP, this.onDragUp, false, 0, true);
                    };
                }
                else
                {
                    this.cardScrollY = (this.cardScrollY + ((this.cardSbTrack.mouseY < this.cardSbThumb.y) ? -(this.cardViewH) : this.cardViewH));
                    this.clampCardScroll();
                    this.applyCardScroll();
                };
            }
            catch(err:Error)
            {
            };
        }

        private function onClaimClick(_arg_1:MouseEvent):void
        {
            try
            {
                if ((((this.paneM == null) || (this.trayClaimBtn == null)) || (!(MailArt.isEnabled(this.trayClaimBtn)))))
                {
                    return;
                };
                this.hub.claim(this.paneM);
            }
            catch(err:Error)
            {
            };
        }

        private function onClaimBlockedOver(_arg_1:MouseEvent):void
        {
            try
            {
                this.blockedTip = true;
                this.rootClass.ui.ToolTip.openWith({"str":"Make room in your inventory first."});
            }
            catch(err:Error)
            {
            };
        }

        private function onClaimBlockedOut(_arg_1:MouseEvent):void
        {
            try
            {
                this.blockedTip = false;
                this.rootClass.ui.ToolTip.close();
            }
            catch(err:Error)
            {
            };
        }

        private function updateCardAnimState():void
        {
            var _local_1:Boolean;
            if (((((!(this.paneM == null)) && (!(this.paneM.att == null))) && (this.paneM.att.length > 0)) && (!(this.hub.isClaimed(this.paneM)))))
            {
                _local_1 = true;
            };
            if (((!(_local_1)) && (getTimer() < this.animDeadline)))
            {
                _local_1 = true;
            };
            if (((_local_1) && (!(this.cardAnimRunning))))
            {
                this.cardAnimRunning = true;
                addEventListener(Event.ENTER_FRAME, this.onCardTick, false, 0, true);
            }
            else
            {
                if (((!(_local_1)) && (this.cardAnimRunning)))
                {
                    this.cardAnimRunning = false;
                    removeEventListener(Event.ENTER_FRAME, this.onCardTick);
                };
            };
        }

        private function onCardTick(_arg_1:Event):void
        {
            var _local_2:int;
            var _local_3:int;
            var _local_4:int;
            try
            {
                _local_2 = getTimer();
                _local_3 = this.cardLast();
                _local_4 = this.cardFirst();
                while (_local_4 < _local_3)
                {
                    if (this.cards[_local_4] != null)
                    {
                        try
                        {
                            MailCard(this.cards[_local_4]).tick(_local_2);
                        }
                        catch(errC:Error)
                        {
                        };
                    };
                    _local_4++;
                };
                this.updateCardAnimState();
            }
            catch(err:Error)
            {
            };
        }


    }
}//package liteAssets.draw

