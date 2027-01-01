// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.draw.MailRow

package liteAssets.draw
{
    import flash.display.Sprite;
    import flash.geom.Matrix;
    import flash.text.TextField;
    import flash.display.Graphics;
    import flash.display.*;
    import flash.geom.*;

    public class MailRow extends Sprite 
    {

        private static const H:int = 58;
        private static var mtx:Matrix = new Matrix();

        public var mail:Object;
        private var rowW:Number = 0;
        private var selected:Boolean = false;
        private var hovered:Boolean = false;
        private var bgShape:Sprite;
        private var unreadBar:Sprite;
        private var envHolder:Sprite;
        private var tfSubject:TextField;
        private var tfFrom:TextField;
        private var tfDate:TextField;
        private var tfExp:TextField;
        private var statusHolder:Sprite;

        public function MailRow()
        {
            mouseChildren = false;
            buttonMode = true;
            this.bgShape = new Sprite();
            addChild(this.bgShape);
            this.unreadBar = new Sprite();
            addChild(this.unreadBar);
            this.envHolder = new Sprite();
            this.envHolder.mouseEnabled = false;
            addChild(this.envHolder);
            this.tfSubject = MailArt.tf(12, 0xBBBBBB, true);
            this.tfSubject.x = 48;
            this.tfSubject.y = 7;
            addChild(this.tfSubject);
            this.tfFrom = MailArt.tf(10, 0x999999);
            this.tfFrom.x = 48;
            this.tfFrom.y = 25;
            addChild(this.tfFrom);
            this.tfDate = MailArt.tf(10, 0x888888);
            this.tfDate.x = 48;
            this.tfDate.y = 39;
            addChild(this.tfDate);
            this.tfExp = MailArt.tf(10, 16740419);
            this.tfExp.y = 39;
            addChild(this.tfExp);
            this.statusHolder = new Sprite();
            this.statusHolder.mouseEnabled = false;
            this.statusHolder.mouseChildren = false;
            addChild(this.statusHolder);
        }

        public function bind(_arg_1:Object, _arg_2:Number, _arg_3:Boolean, _arg_4:Boolean, _arg_5:Boolean):void
        {
            this.mail = _arg_1;
            this.rowW = _arg_2;
            this.selected = _arg_3;
            this.drawBG();
            this.drawEnvelope();
            this.drawSubject();
            this.drawFrom();
            this.drawDate();
            this.drawStatus(_arg_4, _arg_5);
        }

        public function setHover(_arg_1:Boolean):void
        {
            if (((this.hovered == _arg_1) || (this.mail == null)))
            {
                return;
            };
            this.hovered = _arg_1;
            this.drawBG();
        }

        public function destroy():void
        {
            if (parent != null)
            {
                parent.removeChild(this);
            };
            this.bgShape.graphics.clear();
            this.unreadBar.graphics.clear();
            this.envHolder.graphics.clear();
            this.statusHolder.graphics.clear();
            this.mail = null;
        }

        private function drawBG():void
        {
            var _local_1:Graphics = this.bgShape.graphics;
            _local_1.clear();
            if (this.selected)
            {
                mtx.createGradientBox(this.rowW, H, 0, 0, 0);
                _local_1.beginGradientFill(GradientType.LINEAR, [940643, 5971340], [1, 1], [0, 0xFF], mtx);
                _local_1.drawRect(0, 0, this.rowW, H);
                _local_1.endFill();
                _local_1.beginFill(8381420, 0.5);
                _local_1.drawRect(0, 0, this.rowW, 1);
                _local_1.endFill();
            }
            else
            {
                mtx.createGradientBox(this.rowW, H, (Math.PI / 2), 0, 0);
                _local_1.beginGradientFill(GradientType.LINEAR, ((this.hovered) ? [0x2A2A2A, 0x191919] : [0x1B1B1B, 986895]), [1, 1], [0, 0xFF], mtx);
                _local_1.drawRect(0, 0, this.rowW, H);
                _local_1.endFill();
                _local_1.beginFill(0x262626);
                _local_1.drawRect(0, (H - 1), this.rowW, 1);
                _local_1.endFill();
            };
            this.unreadBar.graphics.clear();
            if (this.mail.read != 1)
            {
                this.unreadBar.graphics.beginFill(MailArt.GOLD);
                this.unreadBar.graphics.drawRect(0, 0, 3, H);
                this.unreadBar.graphics.endFill();
            };
        }

        private function drawEnvelope():void
        {
            var _local_1:* = (!(this.mail.read == 1));
            this.envHolder.graphics.clear();
            MailArt.envelope(this.envHolder.graphics, 10, 18, 30, 21, (!(_local_1)), _local_1);
        }

        private function drawSubject():void
        {
            var _local_1:* = (!(this.mail.read == 1));
            this.tfSubject.textColor = ((_local_1) ? 0xFFFFFF : 0xBBBBBB);
            this.tfSubject.text = ((this.mail.subj != null) ? String(this.mail.subj) : "");
            MailArt.cover(this.tfSubject);
            MailArt.fit(this.tfSubject, ((this.rowW - 48) - 30));
        }

        private function drawFrom():void
        {
            this.tfFrom.text = ("From " + ((this.mail.from != null) ? String(this.mail.from) : ""));
            MailArt.cover(this.tfFrom);
            MailArt.fit(this.tfFrom, ((this.rowW - 48) - 30));
        }

        private function drawDate():void
        {
            this.tfDate.text = MailArt.dateShort(Number(this.mail.sent));
            var _local_1:Boolean = ((!(this.mail.exp == null)) && (MailArt.soon(Number(this.mail.exp))));
            this.tfExp.visible = _local_1;
            if (_local_1)
            {
                this.tfExp.text = ("  ·  " + MailArt.expiryText(Number(this.mail.exp)));
                this.tfExp.x = (this.tfDate.x + this.tfDate.width);
            };
        }

        private function drawStatus(_arg_1:Boolean, _arg_2:Boolean):void
        {
            var _local_3:Graphics = this.statusHolder.graphics;
            _local_3.clear();
            var _local_4:Number = (this.rowW - 18);
            var _local_5:Number = 29;
            if (_arg_2)
            {
                MailArt.gift(_local_3, _local_4, _local_5, 16);
            }
            else
            {
                if ((((_arg_1) && (!(this.mail.att == null))) && (this.mail.att.length > 0)))
                {
                    MailArt.check(_local_3, _local_4, _local_5, 7);
                };
            };
        }


    }
}//package liteAssets.draw

