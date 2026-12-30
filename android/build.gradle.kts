import java.io.File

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
    val sameRoot = project.projectDir.toPath().root == newBuildDir.asFile.toPath().root
    if (sameRoot) {
        project.layout.buildDirectory.value(newBuildDir.dir(project.name))
    } else {
        val tempRoot = File(System.getProperty("java.io.tmpdir"), "noe-gradle-build")
        project.layout.buildDirectory.set(File(tempRoot, project.name))
    }
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
