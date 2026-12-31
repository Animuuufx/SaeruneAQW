// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.draw.MinigameSkip

package liteAssets.draw
{
    import flash.display.MovieClip;
    import flash.utils.Timer;
    import flash.events.Event;
    import flash.display.DisplayObject;
    import flash.display.DisplayObjectContainer;
    import flash.events.TimerEvent;
    import flash.display.Stage;
    import flash.display.Loader;
    import flash.events.MouseEvent;
    import flash.display.*;
    import flash.events.*;
    import flash.utils.*;

    public class MinigameSkip 
    {

        private static var game:MovieClip;
        private static var games:Array;
        private static var btn:MovieClip;
        private static var cur:Object;
        private static var done:Object;
        private static var extKey:String = "";


        public static function init(_arg_1:MovieClip):void
        {
            if (game != null)
            {
                return;
            };
            game = _arg_1;
            games = table();
            var _local_2:Timer = new Timer(300);
            _local_2.addEventListener(TimerEvent.TIMER, onTick, false, 0, true);
            _local_2.start();
        }

        public static function noteExt(_arg_1:String):void
        {
            var _local_2:String = String(_arg_1).toLowerCase().split("?")[0];
            var _local_3:int = _local_2.indexOf("/maps/");
            if (_local_3 > -1)
            {
                _local_2 = _local_2.substr((_local_3 + 6));
            };
            while (_local_2.charAt(0) == "/")
            {
                _local_2 = _local_2.substr(1);
            };
            if (_local_2.indexOf("maps/") == 0)
            {
                _local_2 = _local_2.substr(5);
            };
            extKey = _local_2;
        }

        private static function qv(_arg_1:Object, _arg_2:int):int
        {
            return (int(_arg_1.getQuestValue(_arg_2)));
        }

        private static function prog(_arg_1:Object, _arg_2:int):Boolean
        {
            return (Boolean(_arg_1.isQuestInProgress(_arg_2)));
        }

        private static function turnInLater(w:Object, q:int):void
        {
            setTimeout(function ():void
            {
                try
                {
                    w.tryQuestComplete(q);
                }
                catch(e:Error)
                {
                };
            }, 3000);
        }

        private static function cell(map:String, c:String, slot:int, val:int, below:Boolean, progQ:int, item:int, turnIn:int, exitCell:String=null, exitPad:String=null):Object
        {
            return ({
                "map":map,
                "cell":c.toLowerCase(),
                "when":function (_arg_1:Object):Boolean
                {
                    if (((slot > 0) && (!((below) ? (qv(_arg_1, slot) < val) : (qv(_arg_1, slot) == val)))))
                    {
                        return (false);
                    };
                    return ((progQ <= 0) || (prog(_arg_1, progQ)));
                },
                "run":function (_arg_1:Object):void
                {
                    if (item > 0)
                    {
                        _arg_1.getMapItem(item);
                    };
                    if (turnIn > 0)
                    {
                        turnInLater(_arg_1, turnIn);
                    };
                    if (exitCell != null)
                    {
                        _arg_1.moveToCell(exitCell, exitPad);
                    };
                }
            });
        }

        private static function table():Array
        {
            return ([{
                "ext":"minigames/aqwcartgame.swf",
                "run":function (_arg_1:Object):void
                {
                    try
                    {
                        _arg_1.map.resetGems();
                    }
                    catch(e:Error)
                    {
                    };
                    _arg_1.getMapItem(58);
                }
            }, {
                "ext":"minigames/aqwdragonrider.swf",
                "run":function (_arg_1:Object):void
                {
                }
            }, {
                "ext":"events/mogloween2015/minigame/arrowgame.swf",
                "when":function (_arg_1:Object):Boolean
                {
                    return (qv(_arg_1, 97) == 3);
                },
                "run":function (_arg_1:Object):void
                {
                    _arg_1.tryQuestComplete(4601);
                    _arg_1.moveToCell("Enter", "Spawn");
                }
            }, {
                "ext":"sandsea/carpetchase.swf",
                "when":carpet,
                "run":function (_arg_1:Object):void
                {
                    _arg_1.map.checkQS();
                }
            }, {
                "ext":"sandsea/carpetchase-r1.swf",
                "when":carpet,
                "run":function (_arg_1:Object):void
                {
                    _arg_1.map.checkQS();
                }
            }, {
                "ext":"skyguard/airshipchase.swf",
                "run":function (_arg_1:Object):void
                {
                    _arg_1.getMapItem(559);
                }
            }, {
                "ext":"sepulchure/aqwdragonriderseppy.swf",
                "run":function (_arg_1:Object):void
                {
                    _arg_1.getMapItem(5910);
                    _arg_1.tryQuestComplete(0x1900);
                }
            }, {
                "ext":"northlands/game-icedoorr1.swf",
                "run":function (_arg_1:Object):void
                {
                    _arg_1.map.wonCoder();
                }
            }, {
                "ext":"swordhaven/game-castledefense.swf",
                "when":function (_arg_1:Object):Boolean
                {
                    return ((qv(_arg_1, 131) == 12) && (prog(_arg_1, 3092)));
                },
                "run":function (_arg_1:Object):void
                {
                    if (!_arg_1.myAvatar.checkTempItem(1957, 1))
                    {
                        _arg_1.getMapItem(1957);
                    };
                    turnInLater(_arg_1, 3092);
                    cutTarget(_arg_1);
                }
            }, {
                "ext":"throneofdarkness/mysteriousdungeon/jailgame.swf",
                "run":function (_arg_1:Object):void
                {
                    _arg_1.getMapItem(4818);
                    _arg_1.tryQuestComplete(5438);
                    game.loadExternalSWF("ThroneOfDarkness/MysteriousDungeon/Cutscene-Mysterious-Mini1.swf");
                    _arg_1.moveToCell("r2", "Left");
                }
            }, {
                "ext":"events/newyear/2017-18/dogsledrace.swf",
                "when":function (_arg_1:Object):Boolean
                {
                    return (prog(_arg_1, 6146));
                },
                "run":function (_arg_1:Object):void
                {
                    _arg_1.getMapItem(5568);
                    _arg_1.tryQuestComplete(6146);
                }
            }, {
                "ext":"skyguard/dogsledrace.swf",
                "when":function (_arg_1:Object):Boolean
                {
                    return ((qv(_arg_1, 259) == 2) && (prog(_arg_1, 6146)));
                },
                "run":function (_arg_1:Object):void
                {
                    _arg_1.map.checkQS();
                }
            }, {
                "ext":"giant/mini-tablerace.swf",
                "when":function (_arg_1:Object):Boolean
                {
                    return (qv(_arg_1, 29) == 10);
                },
                "run":function (_arg_1:Object):void
                {
                    _arg_1.map.callQuest();
                }
            }, {
                "ext":"j6/minigame1a.swf",
                "when":function (_arg_1:Object):Boolean
                {
                    return (qv(_arg_1, 28) == 11);
                },
                "run":function (_arg_1:Object):void
                {
                    _arg_1.tryQuestComplete(2169);
                    _arg_1.moveToCell("r3", "Left");
                }
            }, {
                "ext":"j6/minigame2r1.swf",
                "when":function (_arg_1:Object):Boolean
                {
                    return (qv(_arg_1, 28) == 12);
                },
                "run":function (_arg_1:Object):void
                {
                    _arg_1.tryQuestComplete(2170);
                    game.loadExternalSWF("J6/J6Chapter4CutE.swf");
                    _arg_1.moveToCell("Cut4", "Left");
                }
            }, {
                "ext":"j6/minigame3.swf",
                "when":function (_arg_1:Object):Boolean
                {
                    return (qv(_arg_1, 28) == 13);
                },
                "run":function (_arg_1:Object):void
                {
                    _arg_1.tryQuestComplete(2171);
                    game.loadExternalSWF("J6/J6Chapter4CutH.swf");
                    _arg_1.moveToCell("Cut5", "Left");
                }
            }, {
                "ext":"j6/j6quizgame.swf",
                "when":function (_arg_1:Object):Boolean
                {
                    return (!(_arg_1.myAvatar.isItemInInventory("Coordinates to Hyperium")));
                },
                "run":function (_arg_1:Object):void
                {
                    _arg_1.getMapItem(109);
                    if (qv(_arg_1, 28) == 0)
                    {
                        _arg_1.tryQuestComplete(674);
                    };
                }
            }, {
                "ext":"events/voltaire/bunnygame.swf",
                "when":function (_arg_1:Object):Boolean
                {
                    return (qv(_arg_1, 74) == 12);
                },
                "run":function (_arg_1:Object):void
                {
                    _arg_1.tryQuestComplete(2021);
                    game.loadExternalSWF("events/voltaire/Cutscene-Voltaire12b-05.swf");
                }
            }, {
                "ext":"throneofdarkness/towerofmirrors/mirrorgame/mirrorgame.swf",
                "when":function (_arg_1:Object):Boolean
                {
                    return (qv(_arg_1, 211) == 7);
                },
                "run":function (_arg_1:Object):void
                {
                    if (!_arg_1.myAvatar.checkTempItem(36147, 1))
                    {
                        _arg_1.getMapItem(4682);
                    };
                    if (_arg_1.cHandle != null)
                    {
                        _arg_1.cHandle.transfer();
                    };
                }
            }, {
                "ext":"doomwood/necrogame/necrogame-r2.swf",
                "when":necroLeft,
                "run":necro
            }, {
                "ext":"doomwood/necrogame/necrogame.swf",
                "when":necroLeft,
                "run":necro
            }, {
                "ext":"darkovia/zorbakcon/snuffasneevilsheep.swf",
                "when":function (_arg_1:Object):Boolean
                {
                    return (qv(_arg_1, 213) == 12);
                },
                "run":function (_arg_1:Object):void
                {
                    _arg_1.getMapItem(4726);
                    turnInLater(_arg_1, 5369);
                }
            }, {
                "map":"cornelis",
                "front":"lockgame",
                "when":function (_arg_1:Object):Boolean
                {
                    return ((qv(_arg_1, 66) == 6) && (!(_arg_1.map.bMap)));
                },
                "run":function (_arg_1:Object):void
                {
                    if (String(_arg_1.map.currentLabel) != "Vault1")
                    {
                        return;
                    };
                    _arg_1.map.bMap = true;
                    game.MsgBox.notify("You did it! The door is now open.");
                    _arg_1.moveToCell("Vault1", "Left");
                }
            }, {
                "ext":"thespan/minigame-iadoa-r1.swf",
                "when":function (_arg_1:Object):Boolean
                {
                    return ((prog(_arg_1, 2505)) && (!(_arg_1.myAvatar.checkTempItem(15016, 3))));
                },
                "run":function (_arg_1:Object):void
                {
                    var _local_2:* = _arg_1.myAvatar;
                    _arg_1.moveToCell(((_local_2.checkTempItem(15016, 2)) ? "p3" : ((_local_2.checkTempItem(15016, 1)) ? "p2" : "p1")), "Left");
                }
            }, {
                "map":"saloon",
                "front":"apop",
                "keep":true,
                "when":function (_arg_1:Object):Boolean
                {
                    return ((!(_arg_1.map.checkArray(2))) && (!(rps(_arg_1) == null)));
                },
                "run":function (_arg_1:Object):void
                {
                    var _local_2:* = rps(_arg_1);
                    _arg_1.map.updateArray(2);
                    if (_local_2 != null)
                    {
                        _local_2.gotoAndStop("Win");
                    };
                }
            }, curse(15, 7093, 6695, "curse1", "Fizz"), curse(17, 7095, 6696, "curse2", "Fizz"), curse(19, 7097, 6697, "curse3", "FizzWin"), {
                "map":"puzzlebox",
                "front":"puzzlegame",
                "when":function (_arg_1:Object):Boolean
                {
                    return (!(_arg_1.myAvatar.checkTempItem(53734, 1)));
                },
                "run":function (_arg_1:Object):void
                {
                    _arg_1.getMapItem(7165);
                    _arg_1.attachMovieFront("Solve");
                }
            }, {
                "map":"cask",
                "front":"puzzlegame",
                "when":function (_arg_1:Object):Boolean
                {
                    return (prog(_arg_1, 3843));
                },
                "run":function (_arg_1:Object):void
                {
                    _arg_1.getMapItem(2952);
                    turnInLater(_arg_1, 3843);
                }
            }, cell("asylumcatacombs", "Lock", 95, 11, true, 2464, 1533, 2464), cell("brightfortress", "Lock", 0, 0, false, 4456, 3649, 4456), cell("dualplane", "Lock", 357, 11, true, 7570, 7460, 7570), cell("greed", "DisarmGame", 243, 6, true, 5939, 5377, 0, "r9a", "Left"), cell("merrowtrench", "Lock", 321, 9, true, 7082, 6691, 7082), cell("tachyon", "Game1", 99, 20, false, 5073, 4448, 5073), cell("tachyon", "Game2", 99, 24, false, 5077, 4452, 5077), cell("tachyon", "Game3", 99, 28, false, 5081, 4455, 5081), cell("hyperspace", "Game", 28, 22, false, 0, 1744, 2839), cell("wormhole", "Game", 201, 7, false, 0, 4428, 5058), cell("meatlab", "Game", 332, 12, false, 0, 6842, 7212), cell("byrodax", "Game", 354, 0, false, 0, 7395, 0)]);
        }

        private static function curse(val:int, q:int, item:int, mc:String, anim:String):Object
        {
            return ({
                "map":"ghostship",
                "cell":"game",
                "when":function (_arg_1:Object):Boolean
                {
                    return ((qv(_arg_1, 321) == val) && (prog(_arg_1, q)));
                },
                "run":function (_arg_1:Object):void
                {
                    try
                    {
                        _arg_1.map[mc].gotoAndPlay(anim);
                    }
                    catch(e:Error)
                    {
                    };
                    _arg_1.getMapItem(item);
                }
            });
        }

        private static function carpet(_arg_1:Object):Boolean
        {
            return ((qv(_arg_1, 36) == 9) && (prog(_arg_1, 971)));
        }

        private static function necroLeft(_arg_1:Object):Boolean
        {
            var _local_2:int = qv(_arg_1, 48);
            return ((_local_2 >= 1) && (_local_2 <= 10));
        }

        private static function necroLocked(_arg_1:Object):Boolean
        {
            if ((((!(extKey.indexOf("doomwood/necrogame/necrogame") == 0)) || (game.mcExtSWF.numChildren == 0)) || (qv(_arg_1, 48) >= 1)))
            {
                return (false);
            };
            game.clearExternamSWF();
            game.MsgBox.notify("The elevator won't move until the tower's book quest is turned in.");
            return (true);
        }

        private static function necro(w:Object):void
        {
            var sent:int;
            var t:Timer;
            sent = -1;
            t = new Timer(1500, 30);
            var step:Function = function (_arg_1:Event=null):void
            {
                if (game.world != w)
                {
                    t.stop();
                    return;
                };
                var _local_2:int = qv(w, 48);
                if (_local_2 > 10)
                {
                    t.stop();
                    w.moveToCell("Cut1", "Left");
                }
                else
                {
                    if (_local_2 != sent)
                    {
                        sent = _local_2;
                        w.tryQuestComplete((1091 + _local_2));
                    };
                };
            };
            t.addEventListener(TimerEvent.TIMER, step);
            (step());
            t.start();
        }

        private static function cutTarget(_arg_1:Object):void
        {
            var _local_2:Object = _arg_1.map.objCutTarget;
            if (_local_2 == null)
            {
                return;
            };
            if (_local_2.strMap != "Reset")
            {
                if (_local_2.strMap != "None")
                {
                    _arg_1.gotoTown(_local_2.strMap, _local_2.strFrame, _local_2.strPad);
                }
                else
                {
                    _arg_1.moveToCell(_local_2.strFrame, _local_2.strPad);
                };
            };
            _local_2.strMap = "Reset";
        }

        private static function mapIs(_arg_1:Object, _arg_2:String):Boolean
        {
            return ((String(_arg_1.strMapName).toLowerCase() == _arg_2) || (String(_arg_1.strMapFileName).toLowerCase().indexOf(_arg_2) > -1));
        }

        private static function findClass(_arg_1:DisplayObjectContainer, _arg_2:String, _arg_3:int):MovieClip
        {
            var _local_5:DisplayObject;
            var _local_6:MovieClip;
            var _local_4:int;
            while (_local_4 < _arg_1.numChildren)
            {
                _local_5 = _arg_1.getChildAt(_local_4);
                if (getQualifiedClassName(_local_5).indexOf(_arg_2) > -1)
                {
                    return (_local_5 as MovieClip);
                };
                if (((_arg_3 > 0) && (_local_5 is DisplayObjectContainer)))
                {
                    _local_6 = findClass(DisplayObjectContainer(_local_5), _arg_2, (_arg_3 - 1));
                    if (_local_6 != null)
                    {
                        return (_local_6);
                    };
                };
                _local_4++;
            };
            return (null);
        }

        private static function rps(_arg_1:Object):MovieClip
        {
            var _local_2:MovieClip = findClass(_arg_1.FG, "Henry_APOP", 4);
            return (((!(_local_2 == null)) && (!(findClass(_local_2, "RPSgame", 1) == null))) ? _local_2 : null);
        }

        private static function pass(_arg_1:Object, _arg_2:Object):Boolean
        {
            return ((_arg_1.when == null) || (_arg_1.when(_arg_2)));
        }

        private static function find(_arg_1:Object):Object
        {
            var _local_2:Object;
            var _local_3:int;
            var _local_5:String;
            var _local_6:String;
            if (((!(game.mcExtSWF == null)) && (game.mcExtSWF.numChildren > 0)))
            {
                _local_3 = 0;
                while (_local_3 < games.length)
                {
                    _local_2 = games[_local_3];
                    if (((_local_2.ext == extKey) && (pass(_local_2, _arg_1))))
                    {
                        return (_local_2);
                    };
                    _local_3++;
                };
                return (null);
            };
            if (((!(_arg_1.FG == null)) && (_arg_1.FG.numChildren > 0)))
            {
                _local_5 = String(_arg_1.frontFile).toLowerCase();
                _local_6 = _local_5.substr((_local_5.lastIndexOf(":") + 1));
                _local_3 = 0;
                while (_local_3 < games.length)
                {
                    _local_2 = games[_local_3];
                    if ((((_local_2.front == _local_6) && (mapIs(_arg_1, _local_2.map))) && (pass(_local_2, _arg_1))))
                    {
                        return (_local_2);
                    };
                    _local_3++;
                };
                return (null);
            };
            var _local_4:String = String(_arg_1.strFrame).toLowerCase();
            _local_3 = 0;
            while (_local_3 < games.length)
            {
                _local_2 = games[_local_3];
                if ((((_local_2.cell == _local_4) && (mapIs(_arg_1, _local_2.map))) && (pass(_local_2, _arg_1))))
                {
                    return (_local_2);
                };
                _local_3++;
            };
            return (null);
        }

        private static function onTick(e:TimerEvent):void
        {
            var w:Object;
            var o:Object;
            try
            {
                w = game.world;
                if (((((!(w == null)) && (!(w.myAvatar == null))) && (!(w.map == null))) && (!(necroLocked(w)))))
                {
                    o = find(w);
                    if (o != done)
                    {
                        done = null;
                    };
                    if (o == done)
                    {
                        o = null;
                    };
                };
            }
            catch(err:Error)
            {
                o = null;
            };
            cur = o;
            if (o == null)
            {
                hide();
                return;
            };
            show((o.ext == null));
        }

        private static function show(_arg_1:Boolean):void
        {
            var _local_3:Class;
            var _local_2:Stage = game.stage;
            if (_local_2 == null)
            {
                return;
            };
            if (btn == null)
            {
                _local_3 = (getDefinitionByName("LPFFrameGenericButton") as Class);
                btn = (new (_local_3)() as MovieClip);
                btn.t1.text = "";
                btn.t2.text = "Skip Minigame";
                btn.btn1.visible = false;
                btn.btn2.visible = true;
                btn.visible = true;
                btn.addEventListener(MouseEvent.CLICK, onSkip, false, 10, true);
            };
            btn.x = (950 - int(btn.btn2.width));
            btn.y = ((_arg_1) ? 10 : (540 - int(btn.btn2.height)));
            if (btn.parent == null)
            {
                _local_2.addChild(btn);
                btn.addEventListener(Event.ENTER_FRAME, onTop, false, 0, true);
            };
        }

        private static function hide():void
        {
            if (((btn == null) || (btn.parent == null)))
            {
                return;
            };
            btn.removeEventListener(Event.ENTER_FRAME, onTop);
            btn.parent.removeChild(btn);
        }

        private static function onTop(_arg_1:Event):void
        {
            var _local_2:Stage = btn.stage;
            if (((!(_local_2 == null)) && (!(_local_2.getChildIndex(btn) == (_local_2.numChildren - 1)))))
            {
                _local_2.setChildIndex(btn, (_local_2.numChildren - 1));
            };
        }

        private static function onSkip(e:MouseEvent):void
        {
            var ldrs:Array;
            var i:int;
            var ldr:Loader;
            e.stopImmediatePropagation();
            var o:Object = cur;
            var w:Object = game.world;
            if (((o == null) || (w == null)))
            {
                return;
            };
            try
            {
                game.mixer.playSound("Click");
            }
            catch(err0:Error)
            {
            };
            done = o;
            cur = null;
            hide();
            if (o.ext != null)
            {
                ldrs = [];
                i = 0;
                while (i < game.mcExtSWF.numChildren)
                {
                    try
                    {
                        ldrs.push(game.mcExtSWF.getChildAt(i).loaderInfo.loader);
                    }
                    catch(err:Error)
                    {
                    };
                    i = (i + 1);
                };
                game.clearExternamSWF();
                for each (ldr in ldrs)
                {
                    try
                    {
                        ldr.unloadAndStop(false);
                    }
                    catch(err2:Error)
                    {
                    };
                };
            }
            else
            {
                if (((!(o.front == null)) && (!(o.keep))))
                {
                    w.removeMovieFront();
                };
            };
            try
            {
                o.run(w);
            }
            catch(err3:Error)
            {
                trace(("[MinigameSkip] " + err3.message));
            };
        }


    }
}//package liteAssets.draw

