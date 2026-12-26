//
// Source code recreated from a .class file by IntelliJ IDEA
// (powered by FernFlower decompiler)
//

package aqworlds.requests;

public class RequestExceptionMessage extends Exception {

    private String type = "warning";

    public RequestExceptionMessage() {
    }

    public RequestExceptionMessage(String msg) {
        super(msg);
    }

    public RequestExceptionMessage(String msg, String type) {
        super(msg);
        this.type = type;
    }

    public String getType() {
        return this.type;
    }
}
