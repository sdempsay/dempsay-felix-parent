package org.dempsay.maven.it.simple;

/**
 * Trivial service API for the dempsay-felix-parent invoker IT.
 *
 * @author Shawn Dempsay {@literal <shawn@dempsay.org>}
 * @since 1.1.0
 */
public interface HelloService {

    /**
     * @return a greeting
     */
    String hello();
}
