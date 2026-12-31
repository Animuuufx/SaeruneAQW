// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//types.SwfLoaderPatch

package types
{
    import flash.utils.ByteArray;
    import __AS3__.vec.Vector;
    import flash.system.ApplicationDomain;
    import flash.system.*;
    import __AS3__.vec.*;
    import flash.utils.*;

    public class SwfLoaderPatch 
    {

        private static const S_LOADER:ByteArray = utf("Loader");
        private static const S_DISPLAY:ByteArray = utf("flash.display");
        private static const S_TYPES:ByteArray = utf("types");
        private static const S_AIR:ByteArray = utf("AirLoader");
        private static const S_GETLOCAL:ByteArray = utf("getLocal");
        private static const MARK:ByteArray = markOf(S_LOADER);
        private static const SKIP:Vector.<int> = skipOf(MARK);
        private static const GL_MARK:ByteArray = markOf(S_GETLOCAL);
        private static const GL_SKIP:Vector.<int> = skipOf(GL_MARK);

        private var b:ByteArray;
        private var p:int;
        private var count:int;
        private var secure:int;

        public function SwfLoaderPatch(_arg_1:ByteArray)
        {
            this.b = _arg_1;
        }

        public static function patch(bytes:ByteArray, dom:ApplicationDomain, url:String):ByteArray
        {
            var sig:int;
            var body:ByteArray;
            var off:int;
            var w:SwfLoaderPatch;
            var out:ByteArray;
            var full:uint;
            try
            {
                if (((((bytes == null) || (bytes.length < 9)) || (!(bytes[1] == 87))) || (!(bytes[2] == 83))))
                {
                    return (bytes);
                };
                sig = bytes[0];
                if ((((!(sig == 70)) && (!(sig == 67))) && (!(sig == 90))))
                {
                    return (bytes);
                };
                if (((!(dom == null)) && (!(AirLoader.trusted[dom] == true))))
                {
                    return (bytes);
                };
                if (!ApplicationDomain.currentDomain.hasDefinition("types.AirLoader"))
                {
                    return (bytes);
                };
                body = bytes;
                off = 8;
                if (sig == 67)
                {
                    body = new ByteArray();
                    body.writeBytes(bytes, 8);
                    body.uncompress();
                    off = 0;
                }
                else
                {
                    if (sig == 90)
                    {
                        if (bytes.length < 17)
                        {
                            return (bytes);
                        };
                        full = uint((((bytes[4] | (bytes[5] << 8)) | (bytes[6] << 16)) | (bytes[7] << 24)));
                        body = new ByteArray();
                        body.endian = Endian.LITTLE_ENDIAN;
                        body.writeBytes(bytes, 12, 5);
                        body.writeUnsignedInt((full - 8));
                        body.writeUnsignedInt(0);
                        body.writeBytes(bytes, 17);
                        body.uncompress(CompressionAlgorithm.LZMA);
                        off = 0;
                    };
                };
                if (((!(hasMark(body, off, MARK, SKIP))) && (!(hasMark(body, off, GL_MARK, GL_SKIP)))))
                {
                    return (bytes);
                };
                w = new SwfLoaderPatch(body);
                out = w.swf(off, bytes[3]);
                if (out == null)
                {
                    trace(("[Load] AirLoader patch skipped (parse): " + url));
                    return (bytes);
                };
                trace(((((("[Load] AirLoader patched " + w.count) + " Loader refs, ") + w.secure) + " secure SharedObjects: ") + url));
                return (out);
            }
            catch(err:Error)
            {
                trace(((("[Load] AirLoader patch failed: " + err) + " ") + url));
            };
            return (bytes);
        }

        private static function utf(_arg_1:String):ByteArray
        {
            var _local_2:ByteArray = new ByteArray();
            _local_2.writeUTFBytes(_arg_1);
            return (_local_2);
        }

        private static function markOf(_arg_1:ByteArray):ByteArray
        {
            var _local_2:ByteArray = new ByteArray();
            _local_2.writeByte(_arg_1.length);
            _local_2.writeBytes(_arg_1);
            return (_local_2);
        }

        private static function skipOf(_arg_1:ByteArray):Vector.<int>
        {
            var _local_4:int;
            var _local_2:int = _arg_1.length;
            var _local_3:Vector.<int> = new Vector.<int>(0x0100, true);
            _local_4 = 0;
            while (_local_4 < 0x0100)
            {
                _local_3[_local_4] = _local_2;
                _local_4++;
            };
            _local_4 = 0;
            while (_local_4 < (_local_2 - 1))
            {
                _local_3[_arg_1[_local_4]] = ((_local_2 - 1) - _local_4);
                _local_4++;
            };
            return (_local_3);
        }

        private static function hasMark(_arg_1:ByteArray, _arg_2:int, _arg_3:ByteArray, _arg_4:Vector.<int>):Boolean
        {
            var _local_7:int;
            var _local_5:int = (_arg_3.length - 1);
            var _local_6:int = (_arg_1.length - _local_5);
            while (_arg_2 < _local_6)
            {
                _local_7 = _local_5;
                while (_arg_1[(_arg_2 + _local_7)] == _arg_3[_local_7])
                {
                    if (_local_7 == 0)
                    {
                        return (true);
                    };
                    _local_7--;
                };
                _arg_2 = (_arg_2 + _arg_4[_arg_1[(_arg_2 + _local_5)]]);
            };
            return (false);
        }

        private static function u30w(_arg_1:ByteArray, _arg_2:int):void
        {
            while (_arg_2 > 127)
            {
                _arg_1.writeByte((_arg_2 | 0x80));
                _arg_2 = (_arg_2 >>> 7);
            };
            _arg_1.writeByte(_arg_2);
        }

        private static function str(_arg_1:ByteArray, _arg_2:ByteArray):void
        {
            u30w(_arg_1, _arg_2.length);
            _arg_1.writeBytes(_arg_2);
        }


        private function u30():int
        {
            var _local_4:int;
            var _local_1:ByteArray = this.b;
            var _local_2:int;
            var _local_3:int;
            do 
            {
                _local_4 = _local_1[this.p++];
                _local_2 = (_local_2 | ((_local_4 & 0x7F) << _local_3));
                _local_3 = (_local_3 + 7);
            } while (((_local_4 > 127) && (_local_3 < 35)));
            return (_local_2);
        }

        private function cnt(_arg_1:int):int
        {
            var _local_2:int = this.u30();
            if (((_local_2 < 0) || (_local_2 > ((_arg_1 - this.p) + 1))))
            {
                throw (new Error("count"));
            };
            return (_local_2);
        }

        private function eq(_arg_1:int, _arg_2:ByteArray):Boolean
        {
            var _local_3:ByteArray = this.b;
            var _local_4:int = _arg_2.length;
            var _local_5:int;
            while (_local_5 < _local_4)
            {
                if (_local_3[(_arg_1 + _local_5)] != _arg_2[_local_5])
                {
                    return (false);
                };
                _local_5++;
            };
            return (true);
        }

        private function copy(_arg_1:ByteArray, _arg_2:int, _arg_3:int):void
        {
            if (_arg_3 > _arg_2)
            {
                _arg_1.writeBytes(this.b, _arg_2, (_arg_3 - _arg_2));
            };
        }

        private function inSet(_arg_1:int, _arg_2:Vector.<int>, _arg_3:int):Boolean
        {
            var _local_4:int = this.p;
            var _local_5:Boolean;
            this.p = _arg_1;
            var _local_6:int = this.u30();
            while (_local_6-- > 0)
            {
                if (_arg_2[this.u30()] == _arg_3)
                {
                    _local_5 = true;
                };
            };
            this.p = _local_4;
            return (_local_5);
        }

        private function swf(_arg_1:int, _arg_2:int):ByteArray
        {
            var _local_6:int;
            var _local_7:int;
            var _local_8:int;
            var _local_9:int;
            var _local_10:int;
            var _local_11:int;
            var _local_12:ByteArray;
            var _local_3:ByteArray = this.b;
            var _local_4:int = _local_3.length;
            var _local_5:Array;
            this.p = ((_arg_1 + ((12 + (4 * (_local_3[_arg_1] >> 3))) >> 3)) + 4);
            while ((this.p + 2) <= _local_4)
            {
                _local_6 = this.p;
                _local_7 = (_local_3[this.p] | (_local_3[(this.p + 1)] << 8));
                this.p = (this.p + 2);
                _local_8 = (_local_7 >> 6);
                _local_9 = (_local_7 & 0x3F);
                if (_local_9 == 63)
                {
                    if ((this.p + 4) > _local_4)
                    {
                        throw (new Error("tag"));
                    };
                    _local_9 = (((_local_3[this.p] | (_local_3[(this.p + 1)] << 8)) | (_local_3[(this.p + 2)] << 16)) | (_local_3[(this.p + 3)] << 24));
                    this.p = (this.p + 4);
                };
                _local_10 = (this.p + _local_9);
                if (((_local_9 < 0) || (_local_10 > _local_4)))
                {
                    throw (new Error("tag"));
                };
                if (((_local_8 == 82) || (_local_8 == 72)))
                {
                    _local_11 = this.p;
                    if (_local_8 == 82)
                    {
                        _local_11 = (_local_11 + 4);
                        while (((_local_11 < _local_10) && (!(_local_3[_local_11] == 0))))
                        {
                            _local_11++;
                        };
                        _local_11++;
                    };
                    if (_local_11 > _local_10)
                    {
                        throw (new Error("tag"));
                    };
                    _local_12 = this.abcBlock(_local_11, _local_10);
                    if (_local_12 != null)
                    {
                        if (_local_5 == null)
                        {
                            _local_5 = [];
                        };
                        _local_5.push(_local_6, (_local_10 - _local_9), _local_11, _local_10, _local_8, _local_12);
                    };
                };
                this.p = _local_10;
                if (_local_8 == 0) break;
            };
            if (_local_5 == null)
            {
                return (null);
            };
            var _local_13:ByteArray = new ByteArray();
            _local_13.endian = Endian.LITTLE_ENDIAN;
            _local_13.writeByte(70);
            _local_13.writeByte(87);
            _local_13.writeByte(83);
            _local_13.writeByte(_arg_2);
            _local_13.writeUnsignedInt(0);
            var _local_14:int = _arg_1;
            var _local_15:int;
            while (_local_15 < _local_5.length)
            {
                this.copy(_local_13, _local_14, _local_5[_local_15]);
                _local_12 = _local_5[(_local_15 + 5)];
                _local_13.writeShort(((_local_5[(_local_15 + 4)] << 6) | 0x3F));
                _local_13.writeUnsignedInt(((_local_5[(_local_15 + 2)] - _local_5[(_local_15 + 1)]) + _local_12.length));
                this.copy(_local_13, _local_5[(_local_15 + 1)], _local_5[(_local_15 + 2)]);
                _local_13.writeBytes(_local_12);
                _local_14 = _local_5[(_local_15 + 3)];
                _local_15 = (_local_15 + 6);
            };
            this.copy(_local_13, _local_14, _local_4);
            _local_13.position = 4;
            _local_13.writeUnsignedInt(_local_13.length);
            _local_13.position = 0;
            return (_local_13);
        }

        private function abcBlock(s:int, e:int):ByteArray
        {
            var i:int;
            var j:int;
            var c:int;
            var k:int;
            var st:int;
            var nm:int;
            var ns:int;
            var ss:int;
            var cp:ByteArray;
            var a:ByteArray = this.b;
            if ((((s + 4) > e) || (!((a[(s + 2)] | (a[(s + 3)] << 8)) == 46))))
            {
                return (null);
            };
            this.p = (s + 4);
            c = this.cnt(e);
            i = 1;
            while (i < c)
            {
                this.u30();
                i = (i + 1);
            };
            c = this.cnt(e);
            i = 1;
            while (i < c)
            {
                this.u30();
                i = (i + 1);
            };
            c = this.cnt(e);
            if (c > 1)
            {
                this.p = (this.p + (8 * (c - 1)));
            };
            var strPos:int = this.p;
            var strN:int = this.cnt(e);
            var strFirst:int = this.p;
            var strs:Vector.<int> = new Vector.<int>(((strN > 0) ? strN : 1), true);
            var air:int = -1;
            var typ:int = -1;
            var gl:int = -1;
            i = 1;
            while (i < strN)
            {
                k = this.u30();
                if (k == 6)
                {
                    if (this.eq(this.p, S_LOADER))
                    {
                        strs[i] = 1;
                    };
                }
                else
                {
                    if (k == 13)
                    {
                        if (this.eq(this.p, S_DISPLAY))
                        {
                            strs[i] = 2;
                        };
                    }
                    else
                    {
                        if (k == 5)
                        {
                            if (this.eq(this.p, S_TYPES))
                            {
                                strs[i] = 3;
                                if (typ < 0)
                                {
                                    typ = i;
                                };
                            };
                        }
                        else
                        {
                            if (k == 9)
                            {
                                if (((air < 0) && (this.eq(this.p, S_AIR))))
                                {
                                    air = i;
                                };
                            }
                            else
                            {
                                if (k == 8)
                                {
                                    if (((gl < 0) && (this.eq(this.p, S_GETLOCAL))))
                                    {
                                        gl = i;
                                    };
                                };
                            };
                        };
                    };
                };
                this.p = (this.p + k);
                i = (i + 1);
            };
            var nsPos:int = this.p;
            var nsN:int = this.cnt(e);
            var nsFirst:int = this.p;
            var nss:Vector.<int> = new Vector.<int>(((nsN > 0) ? nsN : 1), true);
            var tns:int = -1;
            i = 1;
            while (i < nsN)
            {
                k = a[this.p++];
                nm = strs[this.u30()];
                if (k == 22)
                {
                    if (nm == 2)
                    {
                        nss[i] = 1;
                    }
                    else
                    {
                        if (nm == 3)
                        {
                            nss[i] = 2;
                            if (tns < 0)
                            {
                                tns = i;
                            };
                        };
                    };
                };
                i = (i + 1);
            };
            var setPos:int = this.p;
            var setN:int = this.cnt(e);
            var setFirst:int = this.p;
            var sets:Vector.<int> = new Vector.<int>(((setN > 0) ? setN : 1), true);
            i = 1;
            while (i < setN)
            {
                sets[i] = this.p;
                k = this.cnt(e);
                while (k-- > 0)
                {
                    this.u30();
                };
                i = (i + 1);
            };
            var mnPos:int = this.p;
            var mnN:int = this.cnt(e);
            var cand:Vector.<int>;
            var glm:Vector.<Boolean> = ((gl > 0) ? new Vector.<Boolean>(((mnN > 0) ? mnN : 1), true) : null);
            i = 1;
            while (i < mnN)
            {
                st = this.p;
                k = a[this.p++];
                if (((k == 7) || (k == 13)))
                {
                    ns = this.u30();
                    nm = this.u30();
                    if (nm == gl)
                    {
                        glm[i] = true;
                    };
                    if (((nss[ns] == 1) && (strs[nm] == 1)))
                    {
                        if (cand == null)
                        {
                            cand = new Vector.<int>();
                        };
                        cand.push(st, this.p, k, 0);
                    };
                }
                else
                {
                    if (((k == 9) || (k == 14)))
                    {
                        nm = this.u30();
                        ss = this.u30();
                        if (nm == gl)
                        {
                            glm[i] = true;
                        };
                        if ((((strs[nm] == 1) && (ss > 0)) && (this.inSet(sets[ss], nss, 1))))
                        {
                            if (cand == null)
                            {
                                cand = new Vector.<int>();
                            };
                            cand.push(st, this.p, k, ss);
                        };
                    }
                    else
                    {
                        if (((((k == 15) || (k == 16)) || (k == 27)) || (k == 28)))
                        {
                            this.u30();
                        }
                        else
                        {
                            if (k == 29)
                            {
                                this.u30();
                                c = this.cnt(e);
                                while (c-- > 0)
                                {
                                    this.u30();
                                };
                            }
                            else
                            {
                                if (((!(k == 17)) && (!(k == 18))))
                                {
                                    throw (new Error("multiname"));
                                };
                            };
                        };
                    };
                };
                i = (i + 1);
            };
            if (this.p > e)
            {
                throw (new Error("abc"));
            };
            var flips:int;
            if (((!(glm == null)) && (glm.indexOf(true) >= 0)))
            {
                try
                {
                    flips = this.secureFlips(e, glm);
                }
                catch(err:Error)
                {
                    flips = 0;
                };
            };
            this.secure = (this.secure + flips);
            if (cand == null)
            {
                if (flips == 0)
                {
                    return (null);
                };
                cp = new ByteArray();
                this.copy(cp, s, e);
                return (cp);
            };
            var sN:int = ((strN > 0) ? strN : 1);
            var nN:int = ((nsN > 0) ? nsN : 1);
            var zN:int = ((setN > 0) ? setN : 1);
            var addAir:Boolean = (air < 0);
            var addNs:Boolean = (tns < 0);
            var addTyp:Boolean = ((addNs) && (typ < 0));
            if (addAir)
            {
                air = sN++;
            };
            if (addTyp)
            {
                typ = sN++;
            };
            if (addNs)
            {
                tns = nN++;
            };
            var map:Vector.<int>;
            var added:Vector.<int>;
            j = 3;
            while (j < cand.length)
            {
                ss = cand[j];
                if (ss != 0)
                {
                    if (map == null)
                    {
                        map = new Vector.<int>(setN, true);
                        added = new Vector.<int>();
                    };
                    if (map[ss] == 0)
                    {
                        if (((!(addNs)) && (this.inSet(sets[ss], nss, 2))))
                        {
                            map[ss] = ss;
                        }
                        else
                        {
                            map[ss] = zN++;
                            added.push(ss);
                        };
                    };
                    cand[j] = map[ss];
                };
                j = (j + 4);
            };
            var o:ByteArray = new ByteArray();
            this.copy(o, s, strPos);
            u30w(o, sN);
            this.copy(o, strFirst, nsPos);
            if (addAir)
            {
                str(o, S_AIR);
            };
            if (addTyp)
            {
                str(o, S_TYPES);
            };
            u30w(o, nN);
            this.copy(o, nsFirst, setPos);
            if (addNs)
            {
                o.writeByte(22);
                u30w(o, typ);
            };
            u30w(o, zN);
            this.copy(o, setFirst, mnPos);
            if (added != null)
            {
                j = 0;
                while (j < added.length)
                {
                    this.p = sets[added[j]];
                    k = this.u30();
                    st = this.p;
                    i = 0;
                    while (i < k)
                    {
                        this.u30();
                        i = (i + 1);
                    };
                    u30w(o, (k + 1));
                    this.copy(o, st, this.p);
                    u30w(o, tns);
                    j = (j + 1);
                };
            };
            var cur:int = mnPos;
            j = 0;
            while (j < cand.length)
            {
                this.copy(o, cur, cand[j]);
                k = cand[(j + 2)];
                o.writeByte(k);
                if (((k == 7) || (k == 13)))
                {
                    u30w(o, tns);
                    u30w(o, air);
                }
                else
                {
                    u30w(o, air);
                    u30w(o, cand[(j + 3)]);
                };
                cur = cand[(j + 1)];
                j = (j + 4);
            };
            this.copy(o, cur, e);
            this.count = (this.count + (cand.length >> 2));
            return (o);
        }

        private function secureFlips(_arg_1:int, _arg_2:Vector.<Boolean>):int
        {
            var _local_4:int;
            var _local_5:int;
            var _local_6:int;
            var _local_7:int;
            var _local_8:int;
            var _local_3:ByteArray = this.b;
            _local_7 = this.cnt(_arg_1);
            _local_4 = 0;
            while (_local_4 < _local_7)
            {
                _local_6 = this.u30();
                this.u30();
                _local_5 = 0;
                while (_local_5 < _local_6)
                {
                    this.u30();
                    _local_5++;
                };
                this.u30();
                _local_8 = _local_3[this.p++];
                if ((_local_8 & 0x08))
                {
                    _local_5 = this.u30();
                    while (_local_5-- > 0)
                    {
                        this.u30();
                        this.p++;
                    };
                };
                if ((_local_8 & 0x80))
                {
                    _local_5 = 0;
                    while (_local_5 < _local_6)
                    {
                        this.u30();
                        _local_5++;
                    };
                };
                _local_4++;
            };
            _local_7 = this.cnt(_arg_1);
            _local_4 = 0;
            while (_local_4 < _local_7)
            {
                this.u30();
                _local_5 = this.u30();
                while (_local_5-- > 0)
                {
                    this.u30();
                    this.u30();
                };
                _local_4++;
            };
            var _local_9:int = this.cnt(_arg_1);
            _local_4 = 0;
            while (_local_4 < _local_9)
            {
                this.u30();
                this.u30();
                _local_8 = _local_3[this.p++];
                if ((_local_8 & 0x08))
                {
                    this.u30();
                };
                _local_5 = this.u30();
                while (_local_5-- > 0)
                {
                    this.u30();
                };
                this.u30();
                this.traits(_arg_1);
                _local_4++;
            };
            _local_4 = 0;
            while (_local_4 < _local_9)
            {
                this.u30();
                this.traits(_arg_1);
                _local_4++;
            };
            _local_7 = this.cnt(_arg_1);
            _local_4 = 0;
            while (_local_4 < _local_7)
            {
                this.u30();
                this.traits(_arg_1);
                _local_4++;
            };
            _local_7 = this.cnt(_arg_1);
            var _local_10:Vector.<int> = new Vector.<int>();
            _local_4 = 0;
            while (_local_4 < _local_7)
            {
                this.u30();
                this.u30();
                this.u30();
                this.u30();
                this.u30();
                _local_6 = this.u30();
                if (((_local_6 < 0) || ((this.p + _local_6) > _arg_1)))
                {
                    throw (new Error("body"));
                };
                this.scan(this.p, (this.p + _local_6), _arg_2, _local_10);
                this.p = (this.p + _local_6);
                _local_5 = this.u30();
                while (_local_5-- > 0)
                {
                    this.u30();
                    this.u30();
                    this.u30();
                    this.u30();
                    this.u30();
                };
                this.traits(_arg_1);
                _local_4++;
            };
            if (this.p > _arg_1)
            {
                throw (new Error("abc"));
            };
            for each (_local_4 in _local_10)
            {
                _local_3[_local_4] = 39;
            };
            return (_local_10.length);
        }

        private function traits(_arg_1:int):void
        {
            var _local_4:int;
            var _local_5:int;
            var _local_2:ByteArray = this.b;
            var _local_3:int = this.cnt(_arg_1);
            while (_local_3-- > 0)
            {
                this.u30();
                _local_4 = _local_2[this.p++];
                switch ((_local_4 & 0x0F))
                {
                    case 0:
                    case 6:
                        this.u30();
                        this.u30();
                        if (this.u30() != 0)
                        {
                            this.p++;
                        };
                        break;
                    case 1:
                    case 2:
                    case 3:
                    case 4:
                    case 5:
                        this.u30();
                        this.u30();
                        break;
                    default:
                        throw (new Error("trait"));
                };
                if ((_local_4 & 0x40))
                {
                    _local_5 = this.u30();
                    while (_local_5-- > 0)
                    {
                        this.u30();
                    };
                };
            };
        }

        private function scan(_arg_1:int, _arg_2:int, _arg_3:Vector.<Boolean>, _arg_4:Vector.<int>):void
        {
            var _local_7:int;
            var _local_8:int;
            var _local_9:int;
            var _local_5:ByteArray = this.b;
            var _local_6:int = this.p;
            var _local_10:int = (_arg_1 + 2);
            while (_local_10 < (_arg_2 - 3))
            {
                if (_local_5[_local_10] == 38)
                {
                    _local_7 = _local_5[(_local_10 + 1)];
                    if (!(((!(_local_7 == 70)) && (!(_local_7 == 76))) && (!(_local_7 == 79))))
                    {
                        this.p = (_local_10 + 2);
                        _local_8 = this.u30();
                        if (!(((((_local_8 <= 0) || (_local_8 >= _arg_3.length)) || (!(_arg_3[_local_8]))) || (!(this.u30() == 3))) || (this.p > _arg_2)))
                        {
                            _local_9 = (_local_10 - 2);
                            while (((_local_9 >= _arg_1) && (_local_9 >= (_local_10 - 6))))
                            {
                                if (_local_5[_local_9] == 44)
                                {
                                    this.p = (_local_9 + 1);
                                    this.u30();
                                    if (this.p == _local_10)
                                    {
                                        _arg_4.push(_local_10);
                                        break;
                                    };
                                };
                                _local_9--;
                            };
                        };
                    };
                };
                _local_10++;
            };
            this.p = _local_6;
        }


    }
}//package types

