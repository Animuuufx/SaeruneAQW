// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//LPFPanelMergeShop

package 
{
    import flash.geom.Point;
    import flash.geom.*;
    import flash.events.*;
    import flash.text.*;

    public class LPFPanelMergeShop extends LPFPanel 
    {

        private static const PV_X:int = 0;
        private static const COMP_X:int = 327;
        private static const COMP_W:int = 240;
        private static const LIST_X:int = 588;
        private static const LIST_W:int = 338;

        public function LPFPanelMergeShop():void
        {
            x = 0;
            y = 0;
            frames = [];
            fData = {};
        }

        override public function fOpen(_arg_1:Object):void
        {
            var _local_2:Object;
            var _local_5:int;
            while (frames.length > 0)
            {
                if (((!(frames[0].mc == null)) && (!(frames[0].mc.fClose == null))))
                {
                    frames[0].mc.fClose();
                };
                frames.shift();
            };
            fData = _arg_1.fData;
            drawBG(LPFPanelBg2);
            bg.tPane1.text = "Preview";
            bg.tPane2.text = "Components";
            bg.tPane3.text = "Item List";
            bg.tSearch.visible = false;
            bg.mcHouse.visible = false;
            _local_2 = _arg_1.r;
            x = _local_2.x;
            if (_local_2.y > -1)
            {
                y = _local_2.y;
            }
            else
            {
                _local_5 = fParent.numChildren;
                if (_local_5 > 1)
                {
                    y = ((fParent.getChildAt((_local_5 - 2)).y + fParent.getChildAt((_local_5 - 2)).height) + 10);
                }
                else
                {
                    y = 10;
                };
            };
            var _local_3:Point = new Point(0, 0);
            _local_3 = bg.localToGlobal(_local_3);
            bg.y = (bg.y - int((_local_2.y - _local_3.y)));
            w = _local_2.w;
            h = _local_2.h;
            xo = x;
            yo = y;
            if (("closeType" in _arg_1))
            {
                closeType = _arg_1.closeType;
            };
            if (("hideDir" in _arg_1))
            {
                hideDir = _arg_1.hideDir;
            };
            if (("hidePad" in _arg_1))
            {
                hidePad = _arg_1.hidePad;
            };
            if (("xBuffer" in _arg_1))
            {
                xBuffer = _arg_1.xBuffer;
            };
            if (("isOpen" in _arg_1))
            {
                isOpen = _arg_1.isOpen;
            };
            var _local_4:Object = {};
            _local_4 = {};
            _local_4.frame = new LPFFrameBackdrop();
            _local_4.fData = null;
            _local_4.r = {
                "x":(PV_X + 15),
                "y":36,
                "w":290,
                "h":204
            };
            addFrame(_local_4);
            _local_4 = {};
            _local_4.frame = new LPFFrameBackdrop();
            _local_4.fData = null;
            _local_4.r = {
                "x":(PV_X + 15),
                "y":244,
                "w":290,
                "h":101
            };
            addFrame(_local_4);
            _local_4 = {};
            _local_4.frame = new LPFFrameItemPreview();
            _local_4.fData = null;
            _local_4.r = {
                "x":(PV_X + 19),
                "y":40,
                "w":284,
                "h":-1
            };
            _local_4.eventTypes = ["listItemASel"];
            addFrame(_local_4);
            _local_4 = {};
            _local_4.frame = new LPFFrameEnhText();
            _local_4.fData = null;
            _local_4.r = {
                "x":(PV_X + 19),
                "y":245,
                "w":284,
                "h":-1
            };
            _local_4.eventTypes = ["listItemASel"];
            addFrame(_local_4);
            _local_4 = {};
            _local_4.frame = new LPFFrameSimpleList();
            _local_4.fData = {"msg":""};
            _local_4.r = {
                "x":COMP_X,
                "y":50,
                "w":COMP_W,
                "h":-1,
                "maxH":322,
                "vCenter":true,
                "emptyMsg":"<p align='center'>Select an item from the list to see what it needs.<br><br>Parts must be in your backpack.</p>"
            };
            _local_4.eventTypes = ["refreshItems", "listItemASel", "updateQtyValue"];
            addFrame(_local_4);
            _local_4 = {};
            _local_4.frame = new LPFFrameCostDisplay();
            _local_4.fData = null;
            _local_4.r = {
                "x":(PV_X + 222),
                "y":-66,
                "w":-1,
                "h":-1,
                "xPosRule":"centerOnX"
            };
            _local_4.eventTypes = ["listItemASel", "updateQtyValue"];
            addFrame(_local_4);
            _local_4 = {};
            _local_4.frame = new LPFFrameBackdrop();
            _local_4.fData = null;
            _local_4.r = {
                "x":(LIST_X - 6),
                "y":36,
                "w":(LIST_W + 12),
                "h":344
            };
            addFrame(_local_4);
            _local_4 = {};
            _local_4.frame = new LPFFrameMergeListAQ();
            _local_4.fData = {"list":fData.items};
            _local_4.r = {
                "x":LIST_X,
                "y":42,
                "w":LIST_W,
                "h":282
            };
            addFrame(_local_4);
            _local_4 = {};
            _local_4.frame = new LPFFrameGenericButton();
            _local_4.fData = null;
            _local_4.r = {
                "x":(PV_X + 174),
                "y":-40,
                "w":-1,
                "h":-1
            };
            _local_4.eventTypes = ["previewButton1Update"];
            addFrame(_local_4);
            _local_4 = {};
            _local_4.frame = new LPFFrameQtySelector();
            _local_4.fData = null;
            _local_4.r = {
                "x":(PV_X + 41),
                "y":-47.5,
                "w":-1,
                "h":-1
            };
            _local_4.eventTypes = ["listItemASel"];
            addFrame(_local_4);
            bg.btnClose.addEventListener(MouseEvent.CLICK, onCloseClick, false, 0, true);
            if (!(("showDragonLeft" in _arg_1) && (_arg_1.showDragonLeft == true)))
            {
                bg.dragonLeft.visible = false;
            };
            if (!(("showDragonRight" in _arg_1) && (_arg_1.showDragonRight == true)))
            {
                bg.dragonRight.visible = false;
            };
        }


    }
}//package 

