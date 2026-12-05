package com.arkaa.sample;

import static com.tngtech.archunit.core.domain.JavaClass.Predicates.resideInAnyPackage;
import static com.tngtech.archunit.core.domain.JavaClass.Predicates.resideOutsideOfPackage;
import static com.tngtech.archunit.lang.syntax.ArchRuleDefinition.classes;
import static com.tngtech.archunit.lang.syntax.ArchRuleDefinition.noClasses;

import com.tngtech.archunit.junit.AnalyzeClasses;
import com.tngtech.archunit.junit.ArchTest;
import com.tngtech.archunit.lang.ArchRule;

@AnalyzeClasses(packages = "com.arkaa.sample")
class ModuleBoundariesTest {
    @ArchTest
    static final ArchRule domain = classes().that().resideInAPackage("..sample.domain..")
        .should().onlyDependOnClassesThat().resideInAnyPackage(
            "java..", "com.arkaa.sample.domain..", "com.arkaa.kernel..");

    @ArchTest
    static final ArchRule application = noClasses().that().resideInAPackage("..sample.application..")
        .should().dependOnClassesThat().resideInAnyPackage("..sample.adapter..", "..sample.boot..")
        .allowEmptyShould(true);

    @ArchTest
    static final ArchRule adapters = noClasses().that().resideInAPackage("..sample.adapter..")
        .should().dependOnClassesThat().resideInAnyPackage("..sample.domain..", "..sample.boot..")
        .allowEmptyShould(true);

    @ArchTest
    static final ArchRule publicApi = classes().that().resideInAPackage("..sample.api..")
        .should().onlyDependOnClassesThat().resideInAnyPackage(
            "java..", "com.arkaa.sample.api..", "com.arkaa.kernel..");

    @ArchTest
    static final ArchRule otherModules = classes().that().resideInAPackage("com.arkaa.sample..")
        .should().onlyDependOnClassesThat(resideOutsideOfPackage("com.arkaa..")
            .or(resideInAnyPackage("com.arkaa.sample..", "com.arkaa.kernel..", "com.arkaa.*.api..")));
}
