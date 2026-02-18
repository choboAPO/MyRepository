#!/bin/bash
# Path: cloud-storage-protection/.functions.sh
# Helper functions for the CrowdStrike Falcon GCP Bucket Protection demo

all_done(){
    echo -e "$LB"
    echo '╭━━━┳╮╱╱╭╮╱╱╱╭━━━┳━━━┳━╮╱╭┳━━━╮'
    echo '┃╭━╮┃┃╱╱┃┃╱╱╱╰╮╭╮┃╭━╮┃┃╰╮┃┃╭━━╯'
    echo '┃┃╱┃┃┃╱╱┃┃╱╱╱╱┃┃┃┃┃╱┃┃╭╮╰╯┃╰━━╮'
    echo '┃╰━╯┃┃╱╭┫┃╱╭╮╱┃┃┃┃┃╱┃┃┃╰╮┃┃╭━━╯'
    echo '┃╭━╮┃╰━╯┃╰━╯┃╭╯╰╯┃╰━╯┃┃╱┃┃┃╰━━╮'
    echo '╰╯╱╰┻━━━┻━━━╯╰━━━┻━━━┻╯╱╰━┻━━━╯'
    echo -e "$NC"
}

env_destroyed(){
    echo -e "$RD"
    echo '╭━━━┳━━━┳━━━┳━━━━┳━━━┳━━━┳╮╱╱╭┳━━━┳━━━╮'
    echo '╰╮╭╮┃╭━━┫╭━╮┃╭╮╭╮┃╭━╮┃╭━╮┃╰╮╭╯┃╭━━┻╮╭╮┃'
    echo '╱┃┃┃┃╰━━┫╰━━╋╯┃┃╰┫╰━╯┃┃╱┃┣╮╰╯╭┫╰━━╮┃┃┃┃'
    echo '╱┃┃┃┃╭━━┻━━╮┃╱┃┃╱┃╭╮╭┫┃╱┃┃╰╮╭╯┃╭━━╯┃┃┃┃'
    echo '╭╯╰╯┃╰━━┫╰━╯┃╱┃┃╱┃┃┃╰┫╰━╯┃╱┃┃╱┃╰━━┳╯╰╯┃'
    echo '╰━━━┻━━━┻━━━╯╱╰╯╱╰╯╰━┻━━━╯╱╰╯╱╰━━━┻━━━╯'
    echo -e "$NC"
}

# GCP Project ID
gcp_get_project_id() {
    # Get the GCP project ID
    if [ -z "$(gcloud config get-value project 2> /dev/null)" ]; then
        project_ids=$(gcloud projects list --format json | jq -r '.[].projectId')
        project_count=$(wc -w <<< "$project_ids")
        if [ "$project_count" == "1" ]; then
            gcloud config set project "$project_ids"
        else
            gcloud projects list
            echo "Multiple pre-existing GCP projects found. Please select project using the following command before re-trying"
            echo "  gcloud config set project VALUE"
            exit 1
        fi
    fi
    echo "$(gcloud config get-value project 2> /dev/null)"
}

### API FALCON CLOUD LOGIC ###
cs_cloud() {
    case "${cs_falcon_cloud}" in
        us-1)      echo "api.crowdstrike.com";;
        us-2)      echo "api.us-2.crowdstrike.com";;
        eu-1)      echo "api.eu-1.crowdstrike.com";;
        us-gov-1)  echo "api.laggar.gcw.crowdstrike.com";;
        *)         die "Unrecognized Falcon Cloud: ${cs_falcon_cloud}";;
    esac
}


#json_value() {
#    KEY=$1
#    num="eyJhbGciOiJSUzI1NiIsImtpZCI6InB1YmxpYzo3ODdlZjkxZC01YzMxLTQ3YzktYjg0Ni1kNDIzNTk1M2FmYWEiLCJ0eXAiOiJKV1QifQ.eyJhdWQiOltdLCJjbGllbnRfaWQiOiI2OGUwMjc4NDU0Y2U0MDU3OWEyNWVjZDk3NWQwYzNkMSIsImV4cCI6MTc3MDkwNjM5MywiZXh0Ijp7InN1Yl90eXBlIjoiY2xpZW50In0sImlhdCI6MTc3MDkwNDU5MywiaXNzIjoiaHR0cHM6Ly9hcGkuY3Jvd2RzdHJpa2UuY29tLnRvZG8vIiwianRpIjoiOTc1MWZlZDYtMzAyOC00OWYwLWI4ZTQtOGE3NjdhOTFiNTBjIiwibmJmIjoxNzcwOTA0NTkzLCJzY3AiOltdLCJzdWIiOiI2OGUwMjc4NDU0Y2U0MDU3OWEyNWVjZDk3NWQwYzNkMSIsInN1Yl90eXBlIjoiY2xpZW50In0.BQrPB5vRZ1bLaAKFDqJi5dz_wYc51vMHxbRGf27hNpq7h4ySt2m_3JEdtuE47A_Bi9-fEmxc681Z01PBsI16DtoKEp3wHnhYOFnhd_XCujyKAT0y0iMCP36OHGfwUGqplRiIHU096cyluJ5za0RIamY8ItDDKyrBeAVi3AMPzsAamFqWBXbJRc1DeB1CRCevwRg8WFYonw_KHJpLZ7FITv2KzCUJU_Vtrhkn26dVxGy8BWssObc7RObP2qGmW5Cnj90TbQ72M46pnToF0i-mxlXTb0icHbF-3szhSvqznzNSP-R4cHuqjUSYUjMk9qZRS5vfLiU-kmSRSCgAlSVnak2ett0Pc9MBk1ZFi06ekMUcJvchrL6wX1LrFg1LbnuHxIdDaEVLkfWj4T515JDhT6rbRMzvJaOxRg40d61k8gGd412tMmHLZNl-cQYGh2Hb9lZCenAiJcMdnAb7JsZ30macq_1T8yUM9CyrcV8BKPgK8lfZvRmuVhV6iEN4qDcCEwmY3xVlMhjPrGIDhZyWi3AT-RDi4XN1VFnycSNm9MIryOL15sObhf-ZHSIkd33R9p5l5iAxF1YLez7v0oAaSdzL9xZxkVbFdI5lYWAtW7xZmpeYBsBP79d9zGr3LzOC1HxiGy7k91zJ92TTYdxwLRMwe18hlFMEz51Mf5Ru0ko"
#    awk -F"[,:}]" '{for(i=1;i<=NF;i++){if($i~/'"$KEY"'\042/){print $(i+1)}}}' | tr -d '"' | sed -n "${num}p"
#}
#
json_value() {
    KEY=$1
    local input_data="${2:-$(cat)}"
    
    echo "$input_data" | awk -F"[,:}]" '{for(i=1;i<=NF;i++){if($i~/'"$KEY"'\042/){print $(i+1)}}}' | tr -d '"' | head -n 1
}

die() {
    echo -e "$RD"
    echo "Error: $*" >&2
    echo -e "$NC"
    exit 1
}

cs_verify_auth() {
    if ! command -v curl > /dev/null 2>&1; then
        die "The 'curl' command is missing. Please install it before continuing. Aborting..."
    fi
    echo ${FID}
    echo ${FSECRET}
    token_result=$(echo "client_id=$FID&client_secret=$FSECRET" | \
                curl -X POST -s -L "https://$(cs_cloud)/oauth2/token" \
                    -H 'Content-Type: application/x-www-form-urlencoded; charset=utf-8' \
                    --dump-header "${response_headers}" \
                    --data @-)
    token=$(echo "$token_result" | json_value "access_token" | sed 's/ *$//g' | sed 's/^ *//g')
    if [ -z "$token" ]; then
        die "Unable to obtain CrowdStrike Falcon OAuth Token. Response was $token_result"
    fi
}

cs_set_base_url() {
    region_hint=$(grep -i ^x-cs-region: "$response_headers" | head -n 1 | tr '[:upper:]' '[:lower:]' | tr -d '\r' | sed 's/^x-cs-region: //g')
    if [ -z "${region_hint}" ]; then
        die "Unable to obtain region hint from CrowdStrike Falcon OAuth API, something went wrong."
    fi
    cs_falcon_cloud="${region_hint}"
}

download_malicious_examples() {
    max_retries=3

    wget -O malqueryinator.py https://raw.githubusercontent.com/CrowdStrike/falconpy/main/samples/malquery/malqueryinator.py
    python3 -m pip install urllib3==1.26.15 crowdstrike-falconpy

    success=0
    for ((retry_count = 0; retry_count < max_retries; retry_count++)); do
        python3 malqueryinator.py -v ryuk -t wide -f malicious.zip -e 3 -k "$FID" -s "$FSECRET"
        ret=$?
        if [ $ret == 0 ]; then
            echo "Malicious files were succesfully downloaded."
            success=1
            break
        else
            echo "Files not successfully downloaded... retrying."
        fi
    done
    if [ "$success" -ne 1 ]; then
        echo "Malicious files failed to download after $max_retries tries. This could be due to a network error. Try rerunning demo."
        exit 1
    fi

}

configure_cloud_shell() {
    CHDIR="$1"
    BUCKET=$(terraform -chdir=${CHDIR} output -raw demo_bucket)
    FUNCTION_NAME=$(terraform -chdir=${CHDIR} output -raw demo_function_name)

    echo -e "\nConfiguring Cloud Shell for demo...\n"
    [[ -d $TESTS ]] || mkdir $TESTS
    [[ -d ~/.cloudshell ]] || mkdir ~/.cloudshell && touch ~/.cloudshell/no-apt-get-warning
    # SAFE EXAMPLES
    echo -e "Downloading safe sample files...\n"
    wget -q -O $TESTS/unscannable1.png https://www.crowdstrike.com/wp-content/uploads/2023/02/GEN-PANDA_AU_500px-1-300x300.png
    wget -q -O $TESTS/unscannable2.jpg https://www.crowdstrike.com/blog/wp-content/uploads/2018/04/April-Adversary-Stardust.jpg
    sudo cp /usr/bin/whoami $TESTS/safe1.bin
    sudo cp /usr/sbin/ifconfig $TESTS/safe2.bin
    # MALICIOUS EXAMPLES
    echo -e "Malicious file prep...\n"
    download_malicious_examples
    unzip -d "$TESTS" -P infected malicious.zip
    C=0
    # shellcheck disable=SC2045
    for f in $(ls "$TESTS" --hide=**.*); do
        ((C = C + 1))
        mv "$TESTS"/"$f" "$TESTS"/malicious$C.bin
    done
    rm malicious.zip
    rm malqueryinator.py
    # Helper scripts
    echo -e "Copying helper functions...\n"
    sudo cp ./bin/get-findings.sh /usr/local/bin/get-findings
    sudo sed -i "s/FUNCTION/${FUNCTION_NAME}/g" /usr/local/bin/get-findings
    sudo cp ./bin/upload.sh /usr/local/bin/upload
    sudo sed -i "s/BUCKET/${BUCKET//\//\\/}/g" /usr/local/bin/upload
    sudo sed -i "s/TESTS_DIR/${TESTS//\//\\/}/g" /usr/local/bin/upload
    sudo cp ./bin/list-bucket.sh /usr/local/bin/list-bucket
    sudo sed -i "s/BUCKET/${BUCKET//\//\\/}/g" /usr/local/bin/list-bucket
    sudo chmod +x /usr/local/bin/get-findings /usr/local/bin/upload /usr/local/bin/list-bucket
    # Clear screen
    clear
    all_done
    echo -e "Welcome to the CrowdStrike Falcon Existing GCP Bucket Protection demo environment!\n"
    echo -e "The name of your existing bucket is ${BUCKET}.\n"
    echo -e "There are test files in the ${TESTS} folder. \nUse these to test the cloud-function trigger on bucket uploads. \n\nNOTICE: Files labeled \`malicious\` are DANGEROUS!\n"
    echo -e "Use the command \`upload\` to upload all of the test files to your demo bucket.\n"
    echo -e "You can view the contents of your bucket with the command \`list-bucket\`.\n"
    echo -e "Use the command \`get-findings\` to view all findings for your demo bucket.\n"
}
