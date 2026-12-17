package ie.atu.testpackage;

import com.google.gson.Gson;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        System.out.println("Hello, AOOC!");
        System.out.println("Java version: " + Runtime.version().feature());
        System.out.println("Gson is ready: " + new Gson().toJson(Map.of("ready", true)));
    }
}
