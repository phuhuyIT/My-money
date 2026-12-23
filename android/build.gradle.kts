allprojects {
    repositories {
        google()
        mavenCentral()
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

// Workaround for AGP 9.3.1 lint CommentDetector calling JDK 21 List.removeLast()
// when building release APKs with JDK 17.
subprojects {
    tasks.configureEach {
        if (name == "lintVitalAnalyzeRelease" ||
            name == "lintVitalReportRelease" ||
            name == "lintVitalRelease") {
            enabled = false
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
