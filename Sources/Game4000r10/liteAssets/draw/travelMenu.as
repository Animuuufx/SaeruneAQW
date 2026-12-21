// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.draw.travelMenu

package liteAssets.draw
{
    import flash.display.MovieClip;
    import flash.display.SimpleButton;
    import fl.controls.List;
    import flash.text.TextField;
    import fl.controls.TextInput;
    import flash.events.MouseEvent;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import flash.text.*;
    import flash.net.*;
    import flash.utils.*;
    import fl.data.*;
    import flash.filters.*;
    import fl.events.*;
    import com.adobe.utils.*;

    public class travelMenu extends MovieClip 
    {

        public var btnAdd:SimpleButton;
        public var btnClose:SimpleButton;
        public var btnDel:SimpleButton;
        public var btnDown:SimpleButton;
        public var btnExpand:SimpleButton;
        public var btnTravel:SimpleButton;
        public var btnUp:SimpleButton;
        public var frame:MovieClip;
        public var listTravel:List;
        public var txtExpand:TextField;
        public var txtInfo:TextField;
        public var txtTravel:TextInput;
        internal var mapRegex:RegExp = new RegExp("^[a-z0-9]{2,25}(-[1-9][0-9]{0,14})?$", "i");
        internal var rootClass:MovieClip;
        private var lObj:Object;
        private var lIndex:int;

        public function travelMenu(_arg_1:MovieClip)
        {
            this.rootClass = _arg_1;
            this.txtExpand.mouseEnabled = false;
            this.frame.addEventListener(MouseEvent.MOUSE_DOWN, this.onDrag, false, 0, true);
            this.frame.addEventListener(MouseEvent.MOUSE_UP, this.onStopDrag, false, 0, true);
            this.btnAdd.addEventListener(MouseEvent.CLICK, this.onBtnAdd, false, 0, true);
            this.btnDel.addEventListener(MouseEvent.CLICK, this.onBtnDel, false, 0, true);
            this.btnUp.addEventListener(MouseEvent.CLICK, this.onBtnUp, false, 0, true);
            this.btnDown.addEventListener(MouseEvent.CLICK, this.onBtnDown, false, 0, true);
            this.btnTravel.addEventListener(MouseEvent.CLICK, this.onBtnTravel, false, 0, true);
            this.btnExpand.addEventListener(MouseEvent.CLICK, this.onBtnExpand, false, 0, true);
            this.btnClose.addEventListener(MouseEvent.CLICK, this.onBtnClose, false, 0, true);
            if (this.rootClass.litePreference.data.travelList)
            {
                this.listTravel.dataProvider = new DataProvider(this.rootClass.litePreference.data.travelList);
            };
            var _local_2:* = ((this.rootClass.litePreference.data.keys["Travel Menu's Travel"] == null) ? "" : this.rootClass.keyDict[this.rootClass.litePreference.data.keys["Travel Menu's Travel"]]);
            this.txtInfo.text = (('"' + _local_2) + '" to travel to the next map in the list!');
            this.__setProp_txtTravel_mcTravel_Layer1_0();
        }

        public function onBtnClear(_arg_1:MouseEvent):void
        {
            this.listTravel.dataProvider.removeAll();
            this.rootClass.litePreference.data.travelList = this.listTravel.dataProvider.toArray();
            this.rootClass.litePreference.flush();
            this.rootClass.stage.focus = null;
        }

        public function onBtnExpand(_arg_1:MouseEvent):void
        {
            this.txtExpand.text = ((this.txtExpand.text == "+") ? "-" : "+");
            var _local_2:int;
            if (this.frame.visible)
            {
                while (_local_2 < this.numChildren)
                {
                    if (((!(this.getChildAt(_local_2).name == "btnExpand")) && (!(this.getChildAt(_local_2).name == "txtExpand"))))
                    {
                        this.getChildAt(_local_2).visible = false;
                    };
                    _local_2++;
                };
            }
            else
            {
                while (_local_2 < this.numChildren)
                {
                    this.getChildAt(_local_2).visible = true;
                    _local_2++;
                };
            };
            this.rootClass.stage.focus = null;
        }

        public function onDrag(_arg_1:MouseEvent):void
        {
            this.startDrag();
        }

        public function onStopDrag(_arg_1:MouseEvent):void
        {
            this.stopDrag();
        }

        public function onBtnClose(_arg_1:MouseEvent):void
        {
            parent.removeChild(this);
            this.rootClass.stage.focus = null;
        }

        public function onBtnAdd(_arg_1:MouseEvent):void
        {
            if (((!(this.txtTravel.text == "")) && (this.mapRegex.test(this.txtTravel.text))))
            {
                this.listTravel.dataProvider.addItem({"label":StringUtil.trim(this.txtTravel.text)});
                this.rootClass.litePreference.data.travelList = this.listTravel.dataProvider.toArray();
                this.rootClass.litePreference.flush();
            };
            this.txtTravel.text = "";
            this.rootClass.stage.focus = null;
        }

        public function onBtnDel(_arg_1:MouseEvent):void
        {
            if (this.listTravel.selectedIndex > -1)
            {
                this.listTravel.dataProvider.removeItemAt(this.listTravel.selectedIndex);
                this.rootClass.litePreference.data.travelList = this.listTravel.dataProvider.toArray();
                this.rootClass.litePreference.flush();
            };
            this.listTravel.selectedIndex = 0;
            this.rootClass.stage.focus = null;
        }

        public function onBtnUp(_arg_1:MouseEvent):void
        {
            if (this.listTravel.selectedIndex == -1)
            {
                return;
            };
            if (((!(this.listTravel.selectedIndex == -1)) && (!(this.listTravel.selectedIndex == 0))))
            {
                this.lObj = this.listTravel.selectedItem;
                this.lIndex = (this.listTravel.selectedIndex - 1);
                this.listTravel.dataProvider.removeItem(this.listTravel.selectedItem);
                this.listTravel.dataProvider.addItemAt(this.lObj, this.lIndex);
                this.listTravel.selectedIndex = this.lIndex;
            };
            this.rootClass.stage.focus = null;
        }

        public function onBtnDown(_arg_1:MouseEvent):void
        {
            if (this.listTravel.selectedIndex == -1)
            {
                return;
            };
            if (this.listTravel.selectedIndex < (this.listTravel.length - 1))
            {
                this.lObj = this.listTravel.selectedItem;
                this.lIndex = (this.listTravel.selectedIndex + 1);
                this.listTravel.dataProvider.removeItem(this.listTravel.selectedItem);
                this.listTravel.dataProvider.addItemAt(this.lObj, this.lIndex);
                this.listTravel.selectedIndex = this.lIndex;
            };
            this.rootClass.stage.focus = null;
        }

        public function dispatchTravel():void
        {
            this.btnTravel.dispatchEvent(new MouseEvent(MouseEvent.CLICK));
        }

        public function onBtnTravel(_arg_1:MouseEvent):void
        {
            var _local_2:String;
            var _local_3:String;
            var _local_4:String;
            if (this.listTravel.length < 1)
            {
                return;
            };
            if (this.listTravel.selectedIndex == -1)
            {
                this.listTravel.selectedIndex = 0;
            };
            if (this.rootClass.world.myAvatar.dataLeaf.intState == 0)
            {
                this.rootClass.MsgBox.notify("You are dead!");
            }
            else
            {
                if (((!(this.rootClass.world.myAvatar.invLoaded)) || (!(this.rootClass.world.myAvatar.pMC.artLoaded()))))
                {
                    this.rootClass.MsgBox.notify("Character still being loaded.");
                }
                else
                {
                    if (this.rootClass.world.coolDown("tfer"))
                    {
                        _local_2 = this.listTravel.selectedItem.label;
                        this.rootClass.MsgBox.notify(("Joining " + _local_2));
                        _local_3 = "Enter";
                        _local_4 = "Spawn";
                        this.rootClass.world.setReturnInfo(_local_2, _local_3, _local_4);
                        this.rootClass.sfc.sendXtMessage("zm", "cmd", ["tfer", this.rootClass.sfc.myUserName, _local_2, _local_3, _local_4], "str", this.rootClass.world.curRoom);
                        if (((this.rootClass.world.strAreaName.indexOf("battleon") < 0) || (this.rootClass.world.strAreaName.indexOf("battleontown") > -1)))
                        {
                            this.rootClass.menuClose();
                        };
                        this.listTravel.selectedIndex++;
                        if (this.listTravel.selectedIndex > (this.listTravel.length - 1))
                        {
                            this.listTravel.selectedIndex = 0;
                        };
                    }
                    else
                    {
                        this.rootClass.MsgBox.notify("Not able to travel yet, please wait.");
                    };
                };
            };
            this.rootClass.stage.focus = null;
        }

        internal function __setProp_txtTravel_mcTravel_Layer1_0():*
        {
            try
            {
                this.txtTravel["componentInspectorSetting"] = true;
            }
            catch(e:Error)
            {
            };
            this.txtTravel.displayAsPassword = false;
            this.txtTravel.editable = true;
            this.txtTravel.enabled = true;
            this.txtTravel.maxChars = 50;
            this.txtTravel.restrict = "";
            this.txtTravel.text = "";
            this.txtTravel.visible = true;
            try
            {
                this.txtTravel["componentInspectorSetting"] = false;
            }
            catch(e:Error)
            {
            };
        }


    }
}//package liteAssets.draw

