package aqworlds.requests;

public class RequestExceptionModal extends Exception {

    private String glow = "red,medium";

    public RequestExceptionModal() {
    }

    public RequestExceptionModal(String msg) {
        super(msg);
    }

    public RequestExceptionModal(String msg, String glow) {
        super(msg);
        this.glow = glow;
    }

    public String getGlow() {
        return this.glow;
    }

}
