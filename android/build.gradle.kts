allprojects {
    repositories {
        google()
        mavenCentral()
        maven { url = uri("https://jitpack.io") }
    }
    // The engine's own artifacts (group io.flutter) are only in the repository
    // the Flutter Gradle plugin adds. Gradle asks these three first, in every
    // project and plugin that names them, and an error from one fails the
    // build: Maven Central answered 429 and stopped a release (2026-12-11).
    repositories.configureEach {
        if (this is MavenArtifactRepository &&
            url.host in listOf("dl.google.com", "repo.maven.apache.org", "jitpack.io")
        ) {
            content { excludeGroup("io.flutter") }
        }
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
