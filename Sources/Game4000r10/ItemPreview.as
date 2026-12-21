// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//ItemPreview

package 
{
    import flash.display.MovieClip;
    import flash.filters.GlowFilter;
    import flash.display.SimpleButton;
    import flash.events.MouseEvent;
    import flash.events.Event;
    import flash.display.*;
    import flash.events.*;
    import flash.filters.*;

    public class ItemPreview extends MovieClip 
    {

        private static const WHITE_GLOW:GlowFilter = new GlowFilter(0xFFFFFF, 1, 8, 8, 2, 1, false, false);

        public var btnClose:SimpleButton;
        internal var rootClass:MovieClip = MovieClip(Game.root);
        internal var mcStage:MovieClip;
        internal var curItem:Object;
        internal var sLinkArmor:String = "";
        internal var sLinkCape:String = "";
        internal var sLinkHelm:String = "";
        internal var sLinkPet:String = "";
        internal var sLinkWeapon:String = "";
        private var assetLoader:PreviewAssetLoader;

        public function ItemPreview():void
        {
            this.x = 50;
            this.y = 90;
            this.btnClose.addEventListener(MouseEvent.CLICK, this.xClick, false, 0, true);
            this.mcStage = MovieClip(this.addChild(new MovieClip()));
        }

        private function ensureAssetLoader():void
        {
            if (this.assetLoader == null)
            {
                this.assetLoader = new PreviewAssetLoader(this.mcStage, this.rootClass, false);
            };
        }

        private function xClick(_arg_1:MouseEvent):*
        {
            this.btnClose.removeEventListener(MouseEvent.CLICK, this.xClick);
            if (this.assetLoader != null)
            {
                this.assetLoader.dispose();
                this.assetLoader = null;
            };
            this.rootClass.clearModalStack();
        }

        public function loadItem(_arg_1:Object):void
        {
            this.ensureAssetLoader();
            if (this.curItem != _arg_1)
            {
                this.curItem = _arg_1;
                switch (_arg_1.sES)
                {
                    case "Weapon":
                        this.loadWeapon(_arg_1.sFile, _arg_1.sLink);
                        return;
                    case "he":
                        this.loadHelm(_arg_1.sFile, _arg_1.sLink);
                        return;
                    case "ba":
                        this.loadCape(_arg_1.sFile, _arg_1.sLink);
                        return;
                    case "pe":
                        this.loadPet(_arg_1.sFile, _arg_1.sLink);
                        return;
                    case "ar":
                    case "co":
                        this.loadArmor(_arg_1.sFile, _arg_1.sLink);
                        return;
                    case "ho":
                        this.loadHouse(_arg_1.sFile);
                        return;
                    case "hi":
                        this.loadItemFile();
                        return;
                };
            };
        }

        private function clearStage():void
        {
            this.ensureAssetLoader();
            this.assetLoader.clearLoaderStack();
            var _local_1:int = (this.mcStage.numChildren - 1);
            while (_local_1 >= 0)
            {
                this.mcStage.removeChildAt(_local_1);
                _local_1--;
            };
        }

        private function loadWeapon(_arg_1:String, _arg_2:String):void
        {
            this.clearStage();
            this.sLinkWeapon = _arg_2;
            this.assetLoader.loadAsset((Game.serverFilePath + _arg_1), _arg_2, "weapon", this.onLoadWeaponComplete, this.onLoadError);
        }

        private function loadCape(_arg_1:String, _arg_2:String):void
        {
            this.clearStage();
            this.sLinkCape = _arg_2;
            this.assetLoader.loadAsset((Game.serverFilePath + _arg_1), _arg_2, "cape", this.onLoadCapeComplete, this.onLoadError);
        }

        private function loadHelm(_arg_1:String, _arg_2:String):void
        {
            this.clearStage();
            this.sLinkHelm = _arg_2;
            this.assetLoader.loadAsset((Game.serverFilePath + _arg_1), _arg_2, "helm", this.onLoadHelmComplete, this.onLoadError);
        }

        private function loadPet(_arg_1:String, _arg_2:String):void
        {
            this.clearStage();
            this.sLinkPet = _arg_2;
            this.assetLoader.loadAsset((Game.serverFilePath + _arg_1), _arg_2, "pet", this.onLoadPetComplete, this.onLoadError);
        }

        private function loadHouse(_arg_1:String):void
        {
            this.clearStage();
            var _local_2:String = this.curItem.sFile.substring(0, (this.curItem.sFile.length - 4));
            var _local_3:* = (("maps/" + _local_2) + "_preview.swf");
            this.assetLoader.loadAsset((Game.serverFilePath + _local_3), "", "house", this.onLoadHouseComplete, this.onLoadError);
        }

        internal function onLoadHouseComplete(_arg_1:Event, _arg_2:String, _arg_3:String):void
        {
            var _local_8:*;
            var _local_4:String = this.curItem.sFile.substring(0, (this.curItem.sFile.length - 4));
            var _local_5:int = (this.curItem.sFile.lastIndexOf("/") + 1);
            var _local_6:* = (_local_4.substr(_local_5).split("-").join("_") + "_preview");
            var _local_7:Class = this.assetLoader.getDefinition(_local_6);
            if (_local_7 != null)
            {
                _local_8 = new (_local_7)();
                _local_8.x = 150;
                _local_8.y = 200;
                this.mcStage.addChild(_local_8);
                this.addGlow(_local_8);
            };
        }

        private function loadArmor(_arg_1:String, _arg_2:String):void
        {
            this.clearStage();
            this.sLinkArmor = _arg_2;
            var _local_3:* = this.mcStage.addChild(new AvatarMC());
            _local_3.strGender = this.rootClass.world.myAvatar.objData.strGender;
            _local_3.x = 150;
            _local_3.y = 250;
            _local_3.scaleX = (_local_3.scaleY = 1.65);
            _local_3.pAV = this.rootClass.world.myAvatar;
            _local_3.world = MovieClip(Game.root).world;
            _local_3.hideHPBar();
            _local_3.name = "previewMC";
            _local_3.loadArmor(_arg_1, _arg_2);
            this.addGlow(_local_3.mcChar);
        }

        internal function onLoadWeaponComplete(e:Event, linkage:String, type:String):void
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
            mc.x = 150;
            mc.y = 180;
            mc.scaleX = (mc.scaleY = 0.3);
            this.mcStage.addChild(mc);
            this.addGlow(mc);
        }

        internal function onLoadCapeComplete(_arg_1:Event, _arg_2:String, _arg_3:String):void
        {
            var _local_5:*;
            var _local_4:Class = this.assetLoader.getDefinition(this.sLinkCape);
            if (_local_4 != null)
            {
                _local_5 = new (_local_4)();
                _local_5.x = 150;
                _local_5.y = 150;
                _local_5.scaleX = (_local_5.scaleY = 0.5);
                this.mcStage.addChild(_local_5);
                this.addGlow(_local_5);
            };
        }

        internal function onLoadHelmComplete(_arg_1:Event, _arg_2:String, _arg_3:String):void
        {
            var _local_5:*;
            var _local_4:Class = this.assetLoader.getDefinition(this.sLinkHelm);
            if (_local_4 != null)
            {
                _local_5 = new (_local_4)();
                _local_5.x = 170;
                _local_5.y = 200;
                this.mcStage.addChild(_local_5);
                this.addGlow(_local_5);
            };
        }

        internal function onLoadPetComplete(_arg_1:Event, _arg_2:String, _arg_3:String):void
        {
            var _local_5:*;
            var _local_4:Class = this.assetLoader.getDefinition(this.sLinkPet);
            if (_local_4 != null)
            {
                _local_5 = new (_local_4)();
                _local_5.x = 150;
                _local_5.y = 250;
                _local_5.scaleX = (_local_5.scaleY = 2);
                this.mcStage.addChild(_local_5);
                this.addGlow(_local_5);
            };
        }

        private function addGlow(_arg_1:MovieClip):void
        {
            _arg_1.filters = [WHITE_GLOW];
        }

        private function loadItemFile():void
        {
            this.clearStage();
            this.assetLoader.loadAsset((Game.serverFilePath + this.curItem.sFile), this.curItem.sLink, "houseitem", this.onLoadItemFileComplete, this.onLoadError);
        }

        internal function onLoadItemFileComplete(_arg_1:Event, _arg_2:String, _arg_3:String):void
        {
            var _local_5:*;
            var _local_4:Class = this.assetLoader.getDefinition(this.curItem.sLink);
            if (_local_4 != null)
            {
                _local_5 = new (_local_4)();
                _local_5.x = 150;
                _local_5.y = 250;
                if (_local_5.height > 225)
                {
                    _local_5.height = 225;
                    _local_5.scaleX = _local_5.scaleY;
                };
                if (_local_5.width > 275)
                {
                    _local_5.width = 275;
                    _local_5.scaleY = _local_5.scaleX;
                };
                this.mcStage.addChild(_local_5);
                this.addGlow(_local_5);
            };
        }

        private function onLoadError(_arg_1:String):void
        {
            trace(("[Load] ERR ItemPreview load: " + _arg_1));
        }


    }
}//package 

