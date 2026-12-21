// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//spider_fla.mcReport_389

package spider_fla
{
    import flash.display.MovieClip;
    import flash.display.SimpleButton;
    import flash.text.TextField;
    import flash.events.MouseEvent;
    import flash.events.Event;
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

    public dynamic class mcReport_389 extends MovieClip 
    {

        public var bg:MovieClip;
        public var btnClose:SimpleButton;
        public var i0:MovieClip;
        public var i1:MovieClip;
        public var i2:MovieClip;
        public var i3:MovieClip;
        public var submit:MovieClip;
        public var tDesc:TextField;
        public var ti:TextField;
        public var iSel:*;
        public var mc:*;
        public var defaultDesc:String;
        public var tDetailTemplate:*;
        public var rootClass:MovieClip;

        public function mcReport_389()
        {
            addFrameScript(0, this.frame1, 4, this.frame5, 9, this.frame10, 14, this.frame15, 19, this.frame20);
        }

        public function itemClick(_arg_1:MouseEvent):*
        {
            this.iSel = int(MovieClip(_arg_1.currentTarget).name.substr(1));
            var _local_2:* = 0;
            while (_local_2 < 4)
            {
                if (this.mc[("i" + _local_2)] != null)
                {
                    this.mc[("i" + _local_2)].d.f1.visible = (_local_2 == this.iSel);
                };
                _local_2++;
            };
            this.mc.submit.visible = true;
            if (((((this.tDetailTemplate.indexOf(this.tDesc.text) > -1) || (this.tDesc.text == this.defaultDesc)) || (this.tDesc.text == " ")) || (this.tDesc.text == "")))
            {
                this.tDesc.text = this.tDetailTemplate[this.iSel];
            };
        }

        public function submitClick(_arg_1:MouseEvent):*
        {
            var _local_2:* = MovieClip(stage.getChildAt(0));
            var _local_3:* = MovieClip(parent);
            var _local_4:* = " ";
            if (((this.tDesc.text.length > 3) && (!(this.tDesc.text == this.defaultDesc))))
            {
                _local_4 = this.tDesc.text;
            };
            _local_2.world.sendReport(["reportlang", _local_3.fData.unm, this.iSel, _local_4]);
            _local_3.onClose(null);
        }

        public function onClose(_arg_1:Event=null):void
        {
            if (MovieClip(parent).currentLabel != "Init")
            {
                this.rootClass.mixer.playSound("Click");
                MovieClip(parent).gotoAndPlay("Init");
            };
        }

        internal function frame1():*
        {
            this.iSel = -1;
            this.mc = MovieClip(this);
            this.defaultDesc = "Type reason for report here.";
            this.tDetailTemplate = [this.defaultDesc, this.defaultDesc, this.defaultDesc, this.defaultDesc];
            this.rootClass = (stage.getChildAt(0) as MovieClip);
            gotoAndPlay("full");
        }

        internal function frame5():*
        {
            this.i0.addEventListener(MouseEvent.CLICK, this.itemClick, false, 0, true);
            this.i1.addEventListener(MouseEvent.CLICK, this.itemClick, false, 0, true);
            this.i2.addEventListener(MouseEvent.CLICK, this.itemClick, false, 0, true);
            this.i3.addEventListener(MouseEvent.CLICK, this.itemClick, false, 0, true);
            this.submit.addEventListener(MouseEvent.CLICK, this.submitClick, false, 0, true);
            this.btnClose.addEventListener(MouseEvent.CLICK, this.onClose, false, 0, true);
            this.i0.buttonMode = true;
            this.i1.buttonMode = true;
            this.i2.buttonMode = true;
            this.i3.buttonMode = true;
            this.submit.buttonMode = true;
            this.i0.d.f1.visible = false;
            this.i1.d.f1.visible = false;
            this.i2.d.f1.visible = false;
            this.i3.d.f1.visible = false;
            this.submit.visible = false;
            this.ti.text = MovieClip(parent).fData.unm;
        }

        internal function frame10():*
        {
            stop();
        }

        internal function frame15():*
        {
            this.i1.addEventListener(MouseEvent.CLICK, this.itemClick, false, 0, true);
            this.submit.addEventListener(MouseEvent.CLICK, this.submitClick, false, 0, true);
            this.btnClose.addEventListener(MouseEvent.CLICK, this.onClose, false, 0, true);
            this.i1.buttonMode = true;
            this.submit.buttonMode = true;
            this.i1.d.f1.visible = false;
            this.submit.visible = false;
            this.ti.text = MovieClip(parent).fData.unm;
        }

        internal function frame20():*
        {
            stop();
        }


    }
}//package spider_fla

