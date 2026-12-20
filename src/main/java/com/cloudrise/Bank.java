package com.cloudrise;
import com.sun.net.httpserver.HttpServer;
import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;
import java.util.concurrent.atomic.AtomicLong;
public class Bank {
 static AtomicLong requests = new AtomicLong();
 public static int balance(int deposit,int withdrawal){return deposit-withdrawal;}
 public static void main(String[] args) throws Exception {
  HttpServer s=HttpServer.create(new InetSocketAddress(8080),0);
  s.createContext("/", e->{requests.incrementAndGet(); byte[] b="CloudRise Bank - Welcome!".getBytes(StandardCharsets.UTF_8); e.sendResponseHeaders(200,b.length); try(var o=e.getResponseBody()){o.write(b);}});
  s.createContext("/metrics",e->{byte[] b=("# TYPE bank_requests_total counter\nbank_requests_total "+requests.get()+"\n").getBytes(StandardCharsets.UTF_8); e.getResponseHeaders().set("Content-Type","text/plain; version=0.0.4");e.sendResponseHeaders(200,b.length);try(var o=e.getResponseBody()){o.write(b);}});s.start();
 }
}
