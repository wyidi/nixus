mod core;

#[test]
fn plan_one_tf_node() {
    let flake = core::get_flake();

    let tmp_dir = tempfile::tempdir().unwrap();
    println!("{}", tmp_dir.path().display());

    std::fs::write(tmp_dir.path().join("flake.nix"), flake).unwrap();

    let mut path = std::path::PathBuf::from(file!());
    path.pop();
    path.push("fixtures");
    path.push("outputs01.nix");

    std::fs::copy(path, tmp_dir.path().join("outputs.nix")).unwrap();

    use std::process::Command;
    use nixus::Planner;

    let path = std::env::current_dir().unwrap();
    let plan = nixus::ApplyPlanner::new()
                        .current_dir(tmp_dir.path())
                        .plan();

    assert_eq!(plan, nixus::Plan {
        nodes: vec![
            nixus::Node::Terraform {
                id      : String::from("Terraform.A"),
                name    : String::from("A"),
                requires: vec![],
                backend : String::from("opentofu"),

                parsed_input : vec![],
            }
        ],
        order: vec![
            String::from("Terraform.A")
        ],
    });
}

#[test]
fn plan_one_targeted_svc_node() {
    let flake = core::get_flake();

    let tmp_dir = tempfile::tempdir().unwrap();
    println!("{}", tmp_dir.path().display());

    std::fs::write(tmp_dir.path().join("flake.nix"), flake).unwrap();

    let mut path = std::path::PathBuf::from(file!());
    path.pop();
    path.push("fixtures");
    path.push("outputs02.nix");

    std::fs::copy(path, tmp_dir.path().join("outputs.nix")).unwrap();

    use std::process::Command;
    use nixus::Planner;

    let path = std::env::current_dir().unwrap();
    let plan = nixus::TargetedApplyPlanner::new("A")
                            .current_dir(tmp_dir.path())
                            .plan();

    assert_eq!(plan, nixus::Plan {
        nodes: vec![
            nixus::Node::Service {
                id      : String::from("Service.A"),
                name    : String::from("A"),
                requires: vec![]
            }
        ],
        order: vec![
            String::from("Service.A")
        ],
    });
}

#[test]
fn mock_runtime_variable_when_planning(){
    let flake = core::get_flake();

    let tmp_dir = tempfile::tempdir().unwrap();
    println!("{}", tmp_dir.path().display());

    std::fs::write(tmp_dir.path().join("flake.nix"), flake).unwrap();

    let mut path = std::path::PathBuf::from(file!());
    path.pop();
    path.push("fixtures");
    path.push("outputs03.nix");

    std::fs::copy(path, tmp_dir.path().join("outputs.nix")).unwrap();

    use std::process::Command;

    
    let output = Command::new(
        env!("CARGO_BIN_EXE_nixus")
    )
    .arg("plan")
    .current_dir(tmp_dir.path())
    .output()
    .unwrap();

    println!("{}", &String::from_utf8(output.stdout).expect("stdout is not valid UTF-8"));
    println!("{}", &String::from_utf8(output.stderr).expect("stderr is not valid UTF-8"));

    assert!(output.status.success());
}

#[test]
fn pass_runtime_variable_when_applying(){
    let flake = core::get_flake();

    let tmp_dir = tempfile::tempdir().unwrap();
    println!("{}", tmp_dir.path().display());

    std::fs::write(tmp_dir.path().join("flake.nix"), flake).unwrap();

    let mut path = std::path::PathBuf::from(file!());
    path.pop();
    path.push("fixtures");
    path.push("outputs03.nix");

    std::fs::copy(path, tmp_dir.path().join("outputs.nix")).unwrap();

    use std::process::Command;

    
    let output = Command::new(
        env!("CARGO_BIN_EXE_nixus")
    )
    .arg("apply")
    .current_dir(tmp_dir.path())
    .output()
    .unwrap();

    println!("{}", &String::from_utf8(output.stdout).expect("stdout is not valid UTF-8"));
    println!("{}", &String::from_utf8(output.stderr).expect("stderr is not valid UTF-8"));

    assert!(output.status.success());
}

