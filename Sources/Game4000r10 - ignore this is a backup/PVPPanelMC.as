// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//PVPPanelMC

package 
{
    import flash.display.MovieClip;
    import flash.display.SimpleButton;
    import flash.events.Event;
    import flash.events.MouseEvent;
    import flash.display.*;
    import flash.events.*;

    public class PVPPanelMC extends MovieClip 
    {

        public var btnClose:SimpleButton;
        public var cnt:MovieClip;
        private var rootClass:MovieClip = (stage.getChildAt(0) as MovieClip);
        private var world:MovieClip = (rootClass.world as MovieClip);
        private var mcPopup:MovieClip = rootClass.ui.mcPopup;
        private var nextMode:String;
        private var uoLeaf:Object = world.myLeaf();
        private var uoData:Object = world.myAvatar.objData;
        private var itemSel:MovieClip;
        private var pending:Boolean = false;
        private var resultsTicks:int = 0;

        public function PVPPanelMC():void
        {
            addFrameScript(0, this.frame1, 4, this.frame5, 11, this.frame12, 24, this.frame25, 29, this.frame30, 36, this.frame37, 49, this.frame50);
            this.btnClose.addEventListener(MouseEvent.MOUSE_DOWN, this.btnCloseClick, false, 0, true);
        }

        public function openWith(_arg_1:Object):void
        {
            var _local_2:Number;
            this.nextMode = (((!(_arg_1 == null)) && (!(_arg_1.typ == null))) ? String(_arg_1.typ) : null);
            if (((this.nextMode == null) || (!(this.isValidMode(this.nextMode)))))
            {
                _local_2 = ((((!(this.world == null)) && (!(this.world.PVPResults == null))) && (this.world.PVPResults.ts is Number)) ? Number(this.world.PVPResults.ts) : -1);
                this.nextMode = (((_local_2 > 0) && ((new Date().getTime() - _local_2) < 60000)) ? "results" : "maps");
            };
            if (this.isValidMode(this.nextMode))
            {
                if (((!(this.currentLabel == "init")) && (this.currentLabel.indexOf("-out") < 0)))
                {
                    this.gotoAndPlay((this.currentLabel + "-out"));
                }
                else
                {
                    this.gotoAndPlay(this.nextMode);
                };
            };
        }

        public function fClose():void
        {
            this.killCurrentListeners();
        }

        private function playNextMode():void
        {
            this.killCurrentListeners();
            this.btnClose.addEventListener(MouseEvent.MOUSE_DOWN, this.btnCloseClick, false, 0, true);
            this.gotoAndPlay(this.nextMode);
        }

        private function isValidMode(_arg_1:String):Boolean
        {
            var _local_2:Boolean;
            var _local_3:int;
            while (((_local_3 < this.currentLabels.length) && (!(_local_2))))
            {
                if (this.currentLabels[_local_3].name == _arg_1)
                {
                    _local_2 = true;
                };
                _local_3++;
            };
            return (_local_2);
        }

        private function update():void
        {
            if (MovieClip(this).currentLabel == "maps")
            {
                this.updateMaps();
            };
            if (MovieClip(this).currentLabel == "results")
            {
                this.updateResults();
            };
        }

        private function updateMaps():void
        {
            var _local_1:Object;
            var _local_2:MovieClip;
            _local_1 = {};
            while (this.cnt.iList.numChildren > 1)
            {
                this.cnt.iList.removeChildAt(1);
            };
            var _local_3:int;
            var _local_4:int;
            while (_local_4 < this.world.PVPMaps.length)
            {
                _local_1 = this.world.PVPMaps[_local_4];
                if (!_local_1.hidden)
                {
                    _local_2 = this.cnt.iList.addChild(new pvpProto());
                    _local_2.t1.ti.text = _local_1.nam;
                    _local_2.t2.ti.text = _local_1.desc;
                    _local_2.icon.gotoAndStop(_local_1.icon);
                    _local_2.y = (_local_3 * 55);
                    _local_2.iSel = false;
                    _local_2.iHi = false;
                    _local_2.label = _local_1.label;
                    _local_2.warzone = _local_1.warzone;
                    _local_2.hit.alpha = 0;
                    _local_2.hit.buttonMode = true;
                    _local_2.hit.addEventListener(MouseEvent.CLICK, this.onMapItemClick, false, 0, true);
                    _local_2.hit.addEventListener(MouseEvent.MOUSE_OVER, this.onMapItemOver, false, 0, true);
                    _local_2.hit.addEventListener(MouseEvent.MOUSE_OUT, this.onMapItemOut, false, 0, true);
                    _local_3++;
                };
                _local_4++;
            };
            this.cnt.iList.iproto.visible = false;
            this.cnt.body.bJoin.addEventListener(MouseEvent.MOUSE_DOWN, this.btnJoinClick, false, 0, true);
            this.cnt.body.bExit.addEventListener(MouseEvent.MOUSE_DOWN, this.btnExitClick, false, 0, true);
            this.cnt.body.bJoin.visible = false;
            this.cnt.body.bExit.visible = false;
            this.cnt.body.msg.visible = false;
            this.cnt.body.gotoAndPlay("init");
        }

        private function updateResults():void
        {
            this.applyResults();
            this.resultsTicks = 20;
            removeEventListener(Event.ENTER_FRAME, this.resultsSettleTick);
            addEventListener(Event.ENTER_FRAME, this.resultsSettleTick, false, 0, true);
        }

        private function resultsSettleTick(_arg_1:Event):void
        {
            if (((--this.resultsTicks < 0) || (!(this.currentLabel == "results"))))
            {
                removeEventListener(Event.ENTER_FRAME, this.resultsSettleTick);
                return;
            };
            this.applyResults();
        }

        private function applyResults():void
        {
            var mapName:String;
            var o:Object = this.world.PVPResults;
            var t:int = o.team;
            var myTeam:int = -1;
            try
            {
                myTeam = int(this.world.myAvatar.dataLeaf.pvpTeam);
            }
            catch(eMT:Error)
            {
            };
            try
            {
                if (t == myTeam)
                {
                    this.cnt.outlineV.visible = true;
                    this.cnt.outlineL.visible = false;
                }
                else
                {
                    this.cnt.outlineV.visible = false;
                    this.cnt.outlineL.visible = true;
                };
                if (((this.world.PVPFactions.length == 0) || (this.world.PVPFactions[t] == null)))
                {
                    this.cnt.ti.text = ((t == myTeam) ? "You won!" : "You lost!");
                }
                else
                {
                    this.cnt.ti.text = (("The " + this.world.PVPFactions[t].sName) + " team won!");
                };
            }
            catch(eRs:Error)
            {
                trace(("[UI] ERR applyResults: " + eRs.message));
            };
            try
            {
                this.cnt.back_txt.mouseEnabled = false;
                mapName = this.world.strAreaName;
                if (((!(mapName.indexOf("dage1v1") == -1)) || (!(mapName.indexOf("dagepvp") == -1))))
                {
                    this.cnt.back_txt.text = "Legion PvP";
                }
                else
                {
                    if (mapName.indexOf("deathpitbrawl") != -1)
                    {
                        this.cnt.back_txt.text = "Deathpit Arena";
                    }
                    else
                    {
                        this.cnt.back_txt.text = "Doom Arena";
                    };
                };
            }
            catch(eBt:Error)
            {
            };
            try
            {
                this.cnt.btnBack.addEventListener(MouseEvent.CLICK, this.btnBackClick, false, 0, true);
            }
            catch(eBb:Error)
            {
                trace(("[UI] ERR applyResults btnBack: " + eBb.message));
            };
        }

        private function onMapItemClick(_arg_1:MouseEvent):void
        {
            var _local_3:MovieClip;
            var _local_2:MovieClip = (_arg_1.currentTarget.parent as MovieClip);
            _local_2.iHi = false;
            if (!_local_2.iSel)
            {
                this.itemSel = _local_2;
                _local_2.iSel = true;
                _local_2.gotoAndPlay("in2");
            };
            var _local_4:int = 1;
            while (_local_4 < this.cnt.iList.numChildren)
            {
                _local_3 = (this.cnt.iList.getChildAt(_local_4) as MovieClip);
                if (_local_3 != _local_2)
                {
                    if (_local_3.iSel)
                    {
                        _local_3.gotoAndPlay("out2");
                    };
                    if (_local_3.iHi)
                    {
                        _local_3.gotoAndPlay("out1");
                    };
                    _local_3.iSel = false;
                    _local_3.iHi = false;
                };
                _local_4++;
            };
            this.cnt.body.gotoAndStop(_local_2.label);
        }

        private function onMapItemOver(_arg_1:MouseEvent):void
        {
            var _local_3:MovieClip;
            var _local_2:MovieClip = (_arg_1.currentTarget.parent as MovieClip);
            if (((!(_local_2.iHi)) && (!(_local_2.iSel))))
            {
                _local_2.iHi = true;
                _local_2.gotoAndPlay("in1");
            };
            var _local_4:int = 1;
            while (_local_4 < this.cnt.iList.numChildren)
            {
                _local_3 = (this.cnt.iList.getChildAt(_local_4) as MovieClip);
                if (_local_3 != _local_2)
                {
                    if (((_local_3.iHi) && (!(_local_3.iSel))))
                    {
                        _local_3.gotoAndPlay("out1");
                    };
                    _local_3.iHi = false;
                };
                _local_4++;
            };
        }

        private function onMapItemOut(_arg_1:MouseEvent):void
        {
            var _local_2:MovieClip = (_arg_1.currentTarget.parent as MovieClip);
            if (((_local_2.iHi) && (!(_local_2.iSel))))
            {
                _local_2.iHi = false;
                _local_2.gotoAndPlay("out1");
            };
        }

        public function updateBody():void
        {
            var _local_1:MovieClip = this.cnt.body;
            if (this.pending)
            {
                this.pending = false;
            };
            if (this.itemSel.warzone != this.world.PVPQueue.warzone)
            {
                _local_1.bJoin.visible = true;
                _local_1.msg.visible = false;
                _local_1.bExit.visible = false;
            }
            else
            {
                _local_1.bJoin.visible = false;
                _local_1.msg.visible = true;
                _local_1.bExit.visible = true;
            };
        }

        private function killCurrentListeners():void
        {
            removeEventListener(Event.ENTER_FRAME, this.resultsSettleTick);
            try
            {
                if (this.currentLabel == "maps")
                {
                    this.cnt.body.bJoin.removeEventListener(MouseEvent.MOUSE_DOWN, this.btnJoinClick);
                    this.cnt.body.bExit.removeEventListener(MouseEvent.MOUSE_DOWN, this.btnExitClick);
                };
                if (this.currentLabel == "results")
                {
                    this.cnt.btnBack.removeEventListener(MouseEvent.CLICK, this.btnBackClick);
                };
            }
            catch(eKL:Error)
            {
            };
            this.btnClose.removeEventListener(MouseEvent.MOUSE_DOWN, this.btnCloseClick);
        }

        private function btnCloseClick(_arg_1:MouseEvent=null):void
        {
            this.mcPopup.onClose();
        }

        private function btnJoinClick(_arg_1:MouseEvent):void
        {
            if (!this.pending)
            {
                this.pending = true;
                this.world.requestPVPQueue(this.itemSel.warzone);
            };
        }

        private function btnExitClick(_arg_1:MouseEvent):void
        {
            if (!this.pending)
            {
                this.pending = true;
                this.world.requestPVPQueue("none");
            };
        }

        private function btnBackClick(_arg_1:MouseEvent):void
        {
            var _local_3:String;
            var _local_2:String = this.world.strAreaName;
            if (((!(_local_2.indexOf("dage1v1") == -1)) || (!(_local_2.indexOf("dagepvp") == -1))))
            {
                _local_3 = "legionpvp";
            }
            else
            {
                if (_local_2.indexOf("deathpitbrawl") != -1)
                {
                    _local_3 = "deathpitarena";
                }
                else
                {
                    _local_3 = "doomarena";
                };
            };
            this.world.gotoTown(_local_3, "Enter", "Spawn");
            this.mcPopup.onClose();
        }

        internal function frame1():*
        {
            this.openWith(MovieClip(parent).fData);
        }

        internal function frame5():*
        {
            this.update();
        }

        internal function frame12():*
        {
            stop();
        }

        internal function frame25():*
        {
            this.playNextMode();
        }

        internal function frame30():*
        {
            this.update();
        }

        internal function frame37():*
        {
            stop();
        }

        internal function frame50():*
        {
            this.playNextMode();
        }


    }
}//package 

