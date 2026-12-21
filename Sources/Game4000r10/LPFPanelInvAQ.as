// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//LPFPanelInvAQ

package 
{
    import flash.events.*;

    public class LPFPanelInvAQ extends LPFPanel 
    {

        public function LPFPanelInvAQ():void
        {
            x = 0;
            y = 0;
            frames = [];
            fData = {};
        }

        override public function fOpen(_arg_1:Object):void
        {
            var _local_2:Object;
            var _local_3:int;
            while (frames.length > 0)
            {
                if (((!(frames[0].mc == null)) && (!(frames[0].mc.fClose == null))))
                {
                    frames[0].mc.fClose();
                };
                frames.shift();
            };
            fData = _arg_1.fData;
            _local_2 = _arg_1.r;
            x = _local_2.x;
            if (_local_2.y > -1)
            {
                y = _local_2.y;
            }
            else
            {
                _local_3 = fParent.numChildren;
                if (_local_3 > 1)
                {
                    y = ((fParent.getChildAt((_local_3 - 2)).y + fParent.getChildAt((_local_3 - 2)).height) + 10);
                }
                else
                {
                    y = 10;
                };
            };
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
            addFrame({
                "frame":new LPFFrameInvAQ(),
                "fData":fData,
                "r":{
                    "x":0,
                    "y":0,
                    "w":w,
                    "h":h
                }
            });
            drawBG();
            bg.btnClose.addEventListener(MouseEvent.CLICK, onCloseClick, false, 0, true);
            if (mcSearch != null)
            {
                if (mcSearch.parent)
                {
                    mcSearch.parent.removeChild(mcSearch);
                };
                if (("dispose" in mcSearch))
                {
                    mcSearch.dispose();
                };
                mcSearch = null;
            };
            bg.tTitle.visible = true;
            bg.tTitle.text = "Inventory";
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

