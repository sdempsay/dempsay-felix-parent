package org.dempsay.maven.it.simple;

import org.osgi.service.component.annotations.Component;

/**
 * Trivial DS component for the dempsay-felix-parent invoker IT.
 *
 * @author Shawn Dempsay {@literal <shawn@dempsay.org>}
 * @since 1.1.0
 */
@Component(service = HelloService.class)
public class HelloComponent implements HelloService {

    @Override
    public String hello() {
        return "hello";
    }
}
