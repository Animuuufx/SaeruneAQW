// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.mobile.QuestButton

package liteAssets.mobile
{
    import flash.display.Sprite;
    import flash.geom.ColorTransform;
    import flash.display.Shape;
    import flash.text.TextField;
    import flash.display.Stage;
    import flash.events.MouseEvent;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import liteAssets.draw.*;

    public class QuestButton extends Sprite 
    {

        private static const IDENT:ColorTransform = new ColorTransform();
        private static const DARK:ColorTransform = new ColorTransform(0.7, 0.7, 0.7);
        private static const LIT:ColorTransform = new ColorTransform(1, 1, 1, 1, 26, 26, 26);

        private var bw:int;
        private var bh:int;
        private var face:Shape;
        private var tf:TextField;
        private var _enabled:Boolean = true;
        private var hover:Boolean = false;
        private var down:Boolean = false;
        private var st:Stage;

        public function QuestButton(_arg_1:String, _arg_2:int, _arg_3:int, _arg_4:int)
        {
            this.bw = _arg_2;
            this.bh = _arg_3;
            buttonMode = true;
            useHandCursor = true;
            mouseChildren = false;
            this.face = new Shape();
            NativeArt.questFace(this.face.graphics, _arg_2, _arg_3);
            addChild(this.face);
            this.tf = MailArt.tf(_arg_4, 0xFFFFFF, true);
            this.tf.text = _arg_1;
            addChild(this.tf);
            addEventListener(MouseEvent.ROLL_OVER, this.onOver, false, 0, true);
            addEventListener(MouseEvent.ROLL_OUT, this.onOut, false, 0, true);
            addEventListener(MouseEvent.MOUSE_DOWN, this.onDown, false, 0, true);
            this.redraw();
        }

        public function get enabled():Boolean
        {
            return (this._enabled);
        }

        public function set enabled(_arg_1:Boolean):void
        {
            if (_arg_1 == this._enabled)
            {
                return;
            };
            this._enabled = _arg_1;
            mouseEnabled = _arg_1;
            this.redraw();
        }

        public function destroy():void
        {
            this.endPress();
            removeEventListener(MouseEvent.ROLL_OVER, this.onOver);
            removeEventListener(MouseEvent.ROLL_OUT, this.onOut);
            removeEventListener(MouseEvent.MOUSE_DOWN, this.onDown);
        }

        private function onOver(_arg_1:MouseEvent):void
        {
            if (this.hover)
            {
                return;
            };
            this.hover = true;
            this.redraw();
        }

        private function onOut(_arg_1:MouseEvent):void
        {
            if (!this.hover)
            {
                return;
            };
            this.hover = false;
            this.redraw();
        }

        private function onDown(_arg_1:MouseEvent):void
        {
            if (stage == null)
            {
                return;
            };
            this.endPress();
            this.down = true;
            this.st = stage;
            this.st.addEventListener(MouseEvent.MOUSE_UP, this.onUp, false, 0, true);
            this.redraw();
        }

        private function onUp(_arg_1:MouseEvent):void
        {
            this.endPress();
            this.redraw();
        }

        private function endPress():void
        {
            if (this.st != null)
            {
                this.st.removeEventListener(MouseEvent.MOUSE_UP, this.onUp);
                this.st = null;
            };
            this.down = false;
        }

        private function redraw():void
        {
            var _local_2:int;
            var _local_1:Boolean = ((this.down) && (this._enabled));
            _local_2 = ((_local_1) ? 1 : 0);
            this.face.transform.colorTransform = ((_local_1) ? DARK : ((((this.hover) && (this._enabled)) && (!(Mobile.active))) ? LIT : IDENT));
            this.face.y = _local_2;
            alpha = ((this._enabled) ? 1 : 0.4);
            buttonMode = this._enabled;
            this.tf.x = Math.round(((this.bw - this.tf.width) / 2));
            this.tf.y = (Math.round(((this.bh - this.tf.height) / 2)) + _local_2);
        }


    }
}//package liteAssets.mobile

