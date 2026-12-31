// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//interfaceMenu

package 
{
    import flash.display.MovieClip;
    import flash.events.MouseEvent;
    import flash.display.*;
    import flash.events.*;
    import flash.net.*;

    public class interfaceMenu extends MovieClip 
    {

        public var mcMenu:MovieClip;
        private var currentPos:Number;
        private var h:Number = 25.2;
        private var w:Number = 118.25;
        public var btnOpen:String = "";
        private var rootClass:MovieClip;

        public function interfaceMenu(_arg_1:Array, _arg_2:String, _arg_3:MovieClip)
        {
            var _local_4:MovieClip;
            var _local_5:uint;
            super();
            this.btnOpen = _arg_2;
            this.rootClass = _arg_3;
            this.mcMenu = new MovieClip();
            _local_4 = (new menuBottom() as MovieClip);
            _local_4.height--;
            _local_4.width--;
            _local_4.x = (_local_4.x - 43);
            _local_4.y = (_local_4.y - 10.7);
            this.currentPos = (_local_4.y - 2);
            this.mcMenu.addChild(_local_4);
            _local_4 = (new menuListItem() as MovieClip);
            _local_4.x = (_local_4.x + 17);
            _local_4.height = this.h;
            _local_4.width = this.w;
            _local_4.mTxt.text = _arg_1[0].txt;
            _local_4.y = ((this.currentPos - (this.h >> 1)) + 1);
            _local_4.addEventListener(MouseEvent.CLICK, this.onClick, false, 0, true);
            _local_4.buttonMode = true;
            _local_4.mouseChildren = false;
            _local_4.name = _arg_1[0].fct;
            this.currentPos = _local_4.y;
            this.mcMenu.addChild(_local_4);
            _local_5 = 1;
            while (_local_5 < (_arg_1.length - 1))
            {
                _local_4 = (new menuListItem() as MovieClip);
                _local_4.x = (_local_4.x + 17);
                _local_4.height = this.h;
                _local_4.width = this.w;
                _local_4.y = ((this.currentPos - this.h) + 1);
                this.currentPos = _local_4.y;
                _local_4.mTxt.text = _arg_1[_local_5].txt;
                _local_4.addEventListener(MouseEvent.CLICK, this.onClick, false, 0, true);
                _local_4.buttonMode = true;
                _local_4.mouseChildren = false;
                _local_4.name = _arg_1[_local_5].fct;
                this.mcMenu.addChild(_local_4);
                _local_5++;
            };
            _local_4 = (new menuTop() as MovieClip);
            _local_4.height--;
            _local_4.width--;
            _local_4.y = (this.currentPos - _local_4.height);
            _local_4.txt.text = _arg_1[(_arg_1.length - 1)].txt;
            _local_4.x = (_local_4.x + 17);
            this.mcMenu.addChild(_local_4);
        }

        private function onClick(_arg_1:MouseEvent):void
        {
            var _local_3:Function;
            var _local_2:Array = _arg_1.currentTarget.name.split(".");
            switch (_local_2.length)
            {
                case 1:
                    _local_3 = this[_arg_1.currentTarget.name];
                    break;
                case 2:
                    _local_3 = this.rootClass[_local_2[1]];
                    break;
                case 3:
                    _local_3 = this.rootClass.world[_local_2[2]];
                    break;
            };
            (_local_3());
        }

        private function gotoMyHouse():void
        {
            if (((this.rootClass.world.strMapName.toLowerCase() == "house") && (this.rootClass.world.isMyHouse())))
            {
                this.rootClass.world.moveToCell("Enter", "Spawn");
            };
            if (this.rootClass.world.isHouseEquipped())
            {
                this.rootClass.world.gotoHouse(this.rootClass.sfc.myUserName);
            }
            else
            {
                this.rootClass.world.gotoTown("buyhouse", "Enter", "Spawn");
            };
        }

        private function gotoCentaur():void
        {
            this.rootClass.world.gotoTown("buyhouse", "Enter", "Spawn");
        }

        private function toggleHouseInventory():void
        {
            if (!this.rootClass.world.uiLock)
            {
                if (this.rootClass.ui.mcPopup.currentLabel == "HouseInventory")
                {
                    MovieClip(this.rootClass.ui.mcPopup.getChildByName("mcInventory")).fClose();
                }
                else
                {
                    this.rootClass.ui.mcPopup.fOpen("HouseInventory");
                };
            };
        }

        private function charPage():void
        {
            var _local_1:String = this.rootClass.world.myAvatar.objData.strUsername;
            if (this.rootClass.params.strSourceID == "BBGames")
            {
                navigateToURL(new URLRequest(("https://www.aq.com/embed/bbgames/aw-character.asp?id=" + _local_1)), "_blank");
            }
            else
            {
                navigateToURL(new URLRequest(("https://www.aq.com/aw-character.asp?id=" + _local_1)), "_blank");
            };
        }

        private function toggleTempInventory():void
        {
            if (!this.rootClass.world.uiLock)
            {
                if (this.rootClass.ui.mcPopup.currentLabel == "Temp")
                {
                    this.rootClass.ui.mcPopup.onClose();
                }
                else
                {
                    this.rootClass.ui.mcPopup.fOpen("Temp");
                };
            };
        }

        private function toggleInventory():void
        {
            if (!this.rootClass.world.uiLock)
            {
                if (((this.rootClass.ui.mcPopup.currentLabel == "Inventory") || (this.rootClass.ui.mcPopup.currentLabel == "HouseInventory")))
                {
                    MovieClip(this.rootClass.ui.mcPopup.getChildByName("mcInventory")).fClose();
                }
                else
                {
                    this.rootClass.ui.mcPopup.fOpen("Inventory");
                };
            };
        }


    }
}//package 

